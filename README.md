# sub2api_plugin_ws — openai-ws-sse-accelerator 逆向还原

对闭源插件 `openai-ws-sse-accelerator.s2plugin`（v0.2.2，Ed25519 签名 key
`yescode-openai-oauth-transport-v1`）的**反汇编逆向还原**，目标是尽可能重建可读、
可编译、行为等价的源码。

## v0.3.0 本分支扩展：按账号开启 WS

在还原基础上新增账号级 WS 开关（设计见 `docs/adr/0001-*.md`，术语见
`CONTEXT.md`），**完全在插件内实现，不改宿主**：

- `websocket_scope`: `"all"`（默认，全部账号可用 WS，行为同 0.2.2）或
  `"allowlist"`（仅名单内账号）
- `websocket_accounts`: 账号 ID 数组；`allowlist` 模式下空名单 = 无人走 WS
  （fail-closed）；名单外账号的请求经插件直转（普通 HTTPS）
- 在插件配置页（UI）直接编辑；回滚 = 切回 `all` 或禁用插件绑定

注意：新增字段与原版商业二进制**互不兼容**（原版 `DisallowUnknownFields`
会拒收含新字段的配置 JSON），本仓库自此为独立分支。

## 管理端用量记录显示 gWS

配合宿主更新后，`/admin/usage` 的“类型”列可将插件实际使用上游 WS 的新请求显示为 `gWS`。
HTTP 直转与回退保留原类型，宿主原生 WS 仍显示 `WS`，历史记录不变。
此功能需要更新宿主后端、前端并应用数据库迁移，单独更新插件包不会改变页面。
字段语义、部署和验证方法见 [gWS 用量记录说明](docs/usage-gws.md)。

## 逆向结论速览

插件把 OpenAI OAuth 账号的流式 `POST /v1/responses` 请求转换为上游
WebSocket 传输以加速首字延迟（TTFB）：

```
sub2api 宿主 ──gRPC Forward流──▶ 本插件
                                   │ eligibleForWebSocket: POST + /responses + stream:true
                                   │ websocketURL: http→ws / https→wss
                                   │ payload: 请求体 JSON + "type":"response.create"
                                   ▼
                       wss://…/v1/responses
                       Sec-WebSocket-Protocol: websocket-v2
                       OpenAI-Beta: responses_websockets=2026-02-06
                                   │ 每条 WS 消息 {"type":"response.xxx",…}
                                   ▼
                       "data: {json}\n\n" SSE 帧 ──▶ 宿主 ──▶ 下游客户端
```

加速来源：**预热连接复用**（每账号空闲 WS 池 + 会话粘性）+ 跳过 HTTP 层缓冲。

## 目录结构

| 路径 | 说明 |
|---|---|
| `cmd/openai-ws-sse-accelerator/` | main.go（还原） |
| `internal/pluginconfig/` | 配置解析/验证/代理解析（还原） |
| `internal/transport/` | 出站 HTTP 传输池（还原） |
| `internal/wsbridge/` | WebSocket 连接池（还原，核心） |
| `internal/pluginserver/` | gRPC 服务实现（还原，核心） |
| `pkg/pluginapi/v1/` | **公开协议**，取自开源宿主仓库，非还原 |
| `pkg/proxyutil/` | **公开源码**，取自开源宿主仓库，非还原 |
| `ui/` | 插件包内明文资源，原样复制 |
| `disasm/` | 全部 75 个函数的反汇编存档（带 callee 注释） |
| `docs/` | 逆向分析文档（逐函数）+ 函数地址表 |

## 构建

```bash
go build ./cmd/openai-ws-sse-accelerator
```

> 注意：还原版**未包含** `signature.json`——那需要原发布者的 Ed25519 私钥，
> 任何人无法伪造。以还原源码自行构建的产物需在宿主开启
> `plugins.allow_unsigned` 才能加载。

## 还原度声明

- ✅ 高置信：包结构、全部函数名/签名、连接池与转发状态机、WS 协议细节
  （子协议、beta 头、payload 注入、SSE 帧格式、终态判定）
- ⚠️ 中置信：部分配置字段默认值/上限、`http.Transport` 各字段与 Config 偏移的
  对应、`Probe` 的回调接口名
- ❌ 不可恢复：原始注释、变量名、代码排版

依据与方法见 `REVERSE_ENGINEERING.md` 与 `docs/*-analysis.md`。

## 法律

- 上游宿主 [Wei-Shaw/sub2api](https://github.com/Wei-Shaw/sub2api) 为 LGPL-3.0；
  `pkg/pluginapi`、`pkg/proxyutil` 从其取原样文件并保留署名。
- 本还原仅用于互操作研究与学习。原插件为其作者的商业签名发行物，
  重新分发还原产物或用于生产前请自行确认授权。
