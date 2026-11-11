# 逆向工程完整记录：openai-ws-sse-accelerator.s2plugin

> 对象：`openai-ws-sse-accelerator.s2plugin` v0.2.2（16.8 MB，Ed25519 签名
> key_id `yescode-openai-oauth-transport-v1`）
> 产物：本目录下完整可编译的 Go 源码还原 + 反汇编存档 + 逐函数分析文档
> 方法环境：macOS arm64 + llvm-objdump + 自制 pclntab/类型元数据解析工具

---

## 1. 包格式层（无保护）

`.s2plugin` 是普通 ZIP：

```
manifest.json              # id/version/requires/每文件 SHA-256
signature.json             # Ed25519 签名（只防篡改，不加密内容）
runtimes/{darwin-arm64,linux-amd64,linux-arm64}/plugin   # Go 二进制 ×3
ui/index.html + assets/    # 沙箱配置页（明文）
```

## 2. 二进制层（轻度剥离）

`go version -m` 直接读出（构建信息未删除）：

```
go1.27.0  -trimpath  CGO_ENABLED=0
path  github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/cmd/...
mod   github.com/Wei-Shaw/sub2api (devel)
vcs.revision 86f93c28... (2026-09-15, modified)
dep   github.com/coder/websocket     v1.8.14
dep   github.com/hashicorp/go-plugin v1.8.0   ← gRPC + yamux 插件进程协议
dep   google.golang.org/grpc         v1.82.1  ...
```

`-s -w` 剥离了符号表，但 Go 运行时必需的 **pclntab 完整保留**——
用 `debug/gosym` 直接恢复出全部 75 个插件函数的名字与地址边界
（`docs/function-map.md`）。反射类型元数据同样完整保留
（Config 的字段名/json tag/默认值即由此精确还原）。

宿主侧协议 `pkg/pluginapi/v1` 本身开源（LGPL-3.0），已原样取入本项目
（`pkg/pluginapi/`），闭源的只有插件自身实现。

## 3. 核心发现：它到底怎么"加速"

对 OpenAI OAuth 账号的流式 `POST /v1/responses`：

1. **准入**（`eligibleForWebSocket`）：配置开关 + POST + 路径尾
   `/responses`（排除 `/responses/compact`）+ body `"stream":true`
2. **URL 改写**（`websocketURL`）：`http→ws` / `https→wss`，host/path 不变
3. **拨号**（`wsbridge.Acquire`，coder/websocket）：
   - 子协议 `Sec-WebSocket-Protocol: websocket-v2`
   - **`Openai-Beta: responses_websockets=2026-02-06`** ← 上游 Responses
     WebSocket 能力的 beta 灰度开关，插件的全部前提
   - `CompressionMode: CompressionNoContextTakeover`（permessage-deflate）
4. **请求改写**（`prepareWebSocketPayload`）：删 `background` 字段（Codex
   专用）、以 RawMessage 注入 `"type":"response.create"`、提取
   `previous_response_id`
5. **回流**（`parseEvent`+`sendSSEEvent`）：每条 WS 消息要求
   `{"type":..., "response":{"id":"resp_..."}}`（`response` 是对象，
   `response.id` 用于会话粘性），包成 `data: {json}\n\n` SSE 帧
   （**无 `event:` 行**）立即下传；6 种终态（含 canceled 两种拼写）结束，
   仅 `response.completed`/`response.done` 允许连接回池
6. **提速本质**：每账号空闲 WS 连接池（身份指纹 = 账号×代理×URL×9 头
   SHA-256）+ `previous_response_id` 会话粘性（上游会话状态留在原连接），
   省掉每请求 TCP+TLS 握手与 HTTP 层缓冲

## 4. 方法与工具链（可复现）

| 步骤 | 工具/方法 | 产物 |
|---|---|---|
| 1. 解包 | `unzip` | manifest/ui/3 二进制 |
| 2. 构建信息 | `go version -m` | 模块路径、依赖表、git rev |
| 3. 函数表恢复 | `debug/gosym` 读 `__gopclntab`（tool/pcln.go） | 75 函数地址边界 |
| 4. 反汇编 | llvm-objdump 按边界逐函数 | `disasm/*.s` |
| 5. 调用注释 | 自制 adrp+add 解析器对齐 pclntab 地址（tool/annotate.py） | `disasm/*.annot.s`（552 调用点） |
| 6. 字符串常量 | 虚地址→文件偏移读取（tool/vread.go） | 全部中文错误串/头名/协议常量 |
| 7. 内联常量 | MOVK 立即数按小端解码（".completed"、`"data: "` 等） | 终态集合、SSE 帧格式 |
| 8. 类型元数据 | 手工解析 rtype/structType/name 编码（含 json tag） | Config 20 字段、parseEvent 第二字段 `Response struct{ID string "json:\"id\""} "json:\"response\""`（v0.3.4 更正：早期误记为 string） |
| 9. 库源码对照 | GOMODCACHE 中 coder/websocket 源码 | DialOptions+0x38=压缩模式、SetReadLimit |
| 10. 等价验证 | go-plugin 客户端 harness 拉起还原版 | gRPC 全部配置面 RPC 正确应答 |

深度分析由 4 个并行子任务完成（每包一份逐函数文档）：
`docs/pluginconfig-analysis.md`、`docs/transport-analysis.md`、
`docs/wsbridge-analysis.md`、`docs/pluginserver-analysis.md`。

## 5. 还原产物结构

```
cmd/openai-ws-sse-accelerator/main.go   # pluginv1.Serve(New())（已验证）
internal/pluginconfig/config.go         # Config 20 字段精确还原（反射元数据）
internal/transport/pool.go              # 账号×代理分桶传输池 + LRU + http2
internal/wsbridge/pool.go               # WS 连接池：三级 Acquire/粘性/惰性清理
internal/pluginserver/server.go         # gRPC 全部方法 + Forward 状态机
pkg/pluginapi/v1/                       # 开源协议（原样引入）
pkg/proxyutil/dialer.go                 # 开源代理工具（原样引入）
ui/                                     # 包内明文资源（原样复制）
disasm/                                 # 反汇编存档（.annot.s 带调用注释）
docs/                                   # 逆向文档
test/e2e/                               # 等价性验证 harness
```

## 6. 验证结果

还原版编译通过（`go build ./...`、`go vet` 干净），并用 hashicorp
go-plugin 客户端真实拉起、走 gRPC 验证：

```
GetInfo    → id/version/capability 与原版 rodata 常量一致
Health     → healthy=true（两池就绪）
Validate() → 空配置归一化输出与原版默认值模板逐字段一致：
             10/30/300/90/2/256MiB/16MiB/5000/240/120/240/90/10/30/true/"account"
Validate(bad/unknown/proxy) → 与 rodata 中文错误串逐字一致
```

原版二进制在本测试机（macOS 25.5）被 Gatekeeper/加载器阻断在 dyld 阶段
（错误 cookie 也不出现 go-plugin 标准拒绝信息，证明未进入 Go 代码），
无法做同机 A/B；其真实部署环境为 Linux 宿主内嵌解包执行，不受此影响。
所有还原依据均为指令级静态证据，不依赖运行时行为。

## 7. 置信度分级

| 级别 | 内容 |
|---|---|
| **精确**（元数据/字节级证据） | Config 全部字段名/tag/默认值/校验规则；全部错误文案；WS 子协议与 beta 头；payload 注入方式；SSE 帧格式；终态集合；连接池三个 map 的键值类型与决策树；hop-by-hop 与受保护头清单；magic cookie；Server/Pool/conn/Lease 结构体布局 |
| **高置信**（多证据交叉） | transport entry 字段语义；LRU 驱逐策略；粘性命中条件（key 未漂移）；`SetReadLimit` 时机；`Start/End/Error` 帧字段取值 |
| **推测**（已在代码注释标注） | transport.Probe 的回调接口形状；个别变量名/函数内局部控制流顺序；json Marshal 的键序与上游是否完全一致 |

**不可恢复**：原始注释、变量名、文件内的代码排版。本还原的代码风格
（中文注释、命名习惯）为还原者按上下文拟写。

## 8. 上游对照来源

- 协议与文档：`Wei-Shaw/sub2api`（LGPL-3.0）`backend/pkg/pluginapi/`
- 代理实现：同仓库 `backend/internal/pkg/proxyutil/dialer.go`（插件直接
  链接此内部包，本项目原样引入）
- WebSocket 库：`github.com/coder/websocket v1.8.14`
- 插件进程协议：`github.com/hashicorp/go-plugin v1.8.0`
