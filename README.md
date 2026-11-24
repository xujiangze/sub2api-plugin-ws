# sub2api_plugin_ws — openai-ws-sse-accelerator 逆向还原

对闭源插件 `openai-ws-sse-accelerator.s2plugin`（v0.2.2，Ed25519 签名 key
`yescode-openai-oauth-transport-v1`）的**反汇编逆向还原**，目标是尽可能重建可读、
可编译、行为等价的源码。

## v0.4.3：Plus 代理池故障切换、默认池与绑定修正

本版修正 v0.4.2 复查发现的问题，并按需求新增默认池。**完全在插件内实现，不改宿主，默认不启用。**

### 新增：所有 Plus 账号默认使用的代理池

配置页「默认代理池（所有 Plus 账号）」对应 `plus_proxy_default_pool_id`，默认空（不启用）。设置后，没有单独分配的账号在请求符合 Plus 条件时使用该池；单独分配的池优先。新加入的 Plus 账号无需逐个登记即可生效。套餐判断规则不变：Pro、Team、Business、Enterprise、Free 及无法确认套餐的请求仍走原代理策略。

```json
{
  "plus_proxy_default_pool_id": "plus-us"
}
```

### 节点故障：在插件内换节点重试

- 只有请求尚未发出时的失败才算节点故障：代理拒绝连接、代理认证失败（含 407）、建连或 TLS 超时、WS 握手没有收到任何响应。上游返回 4xx/5xx、上游拒绝 WS 握手都说明节点可用，不会触发切换。
- 故障节点暂停使用：首次 15 秒，连续失败依次加倍，最长 5 分钟；收到上游响应（或新建连接成功发出请求）后立即恢复。最后一个可试节点、单节点池的失败同样会记录。新会话不会选暂停中的节点；全部节点都在暂停时，选最早恢复的那个，不会直接报错。
- 本次请求在发出前遇到节点故障会立即换节点；该节点上**其他已绑定的会话**在节点**连续失败 2 次**后才主动迁走，避免一次偶发失败让同节点的所有会话一起换 IP；新会话在节点首次失败后就会避开它。
- 同一请求内自动换节点：请求发出前节点失败时，会话改绑到下一个最空闲的正常节点并从头重试，时区与缓存身份按新出口重新计算。每次请求最多尝试 3 个节点；已经发出字节的请求绝不重发，`RequestSent` 含义不变。
- Plus 池节点的 TCP 建连超时上限为 10 秒（低于全局握手超时时按全局设置），以便尽快切换；WS 与 TLS 握手超时不变。HTTP 复用的空闲连接失效时仍先在同一节点重拨一次；新建连接失败则直接换节点。WS 复用的空闲连接写入失败时，按原规则视为请求可能已发出（`RequestSent=true`），不会换节点重发。
- 尝试过的节点全部失败时，才返回 `PLUGIN_UPSTREAM_TRANSPORT`（`RequestSent=false`），由宿主按原规则切换账号。池内有其他可用节点时，单个节点故障不会再让宿主把账号停调度；单节点池的节点故障仍会交给宿主处理。

### 绑定：失效时换节点而不是报错

- 会话平时固定在所选节点；**节点连续故障、节点被移除、代理 URL 或凭据被修改、账号改用其他池、插件重启时，会话会换到其他节点，出口 IP 可能变化。**
- 不认识的 `previous_response_id`（启用前或插件重启前的会话）直接按新会话进入代理池，只换一次出口，不再长期绕开代理池。
- 同一个 `previous_response_id` 与会话标识指向不同绑定时，以响应链为准，并把会话改指向该绑定；被多个会话登记的响应 ID 会被忽略，不再报错。
- session 键按优先级只取第一个稳定标识：请求体中的 thread → 请求头中的 thread → session/conversation 标识 → `prompt_cache_key`。多带或少带其他字段不会再被当成新会话；WS 连接隔离仍比较全部字段。

### 名额：满了也不拒绝请求

- 没有稳定会话标识的请求不占绑定名额，按最空闲节点转发；响应完成后只记录「响应 ID → 节点」，供续聊找回，该索引有界并淘汰最旧记录。
- 绑定名额（默认 65,536）满时淘汰最久未使用的空闲绑定；全部绑定都在使用时，本次请求不登记会话，照常转发。不再出现 v0.4.2 的「容量不足」报错。

### WS 连接

- Plus 池会话恢复按会话桶计算空闲上限（`max_idle_websockets_per_account`，默认 4），同一账号的多个会话不再互相关闭对方的粘性连接；所有 Plus 空闲连接另以 `max_cached_transports` 作为总量上限。
- 没有稳定会话标识的请求在同一账号、同一节点上共用一组连接桶，复用空闲连接，不会每个请求各留一条空闲连接，也就不会挤掉正常会话的粘性连接。
- Plus 池连接只在关闭 WS、WS 相关设置（TCP keepalive、最大消息、附加请求头、时区设置）变化或账号不再允许 WS 时才回收；修改全局 `proxy_mode`/固定代理不再回收它们。

### 已知限制

绑定与节点健康状态只保存在**插件进程内存**：重启后重新选节点；多实例部署时各实例独立选择和计数。插件只能识别本进程观察到的失败；同一代理 URL 背后由服务商自行轮换 IP 的行为不受插件控制。页面「测试」仍只校验已保存配置的结构，不逐节点联网探测。

## v0.4.2：Plus 专属代理池与 session 出口绑定

> 绑定、失败与容量语义已由 v0.4.3 更新：下文「绑定节点被移除时失败」「未识别的历史响应链保留原代理」「容量不足时显式失败」均已改为换节点或照常转发，以上方 v0.4.3 说明为准。

**完全在插件内实现，不改宿主，默认不启用。** 配置页新增「Plus 代理池」：先创建包含若干代理 URL 的池，再为宿主中的账号 ID 选择一个池。账号不能同时绑定多个池；不配置账号映射就保持 v0.4.1 的代理行为。当前宿主未提供配置页账号/代理目录接口，因此按宿主账号 ID 和代理 URL 配置，不修改宿主账号设置。

```json
{
  "plus_proxy_pools": [
    {
      "id": "plus-us",
      "name": "Plus 美国出口",
      "proxy_urls": [
        "http://user:password@proxy-a.example:8080",
        "socks5h://user:password@proxy-b.example:1080"
      ]
    }
  ],
  "plus_proxy_accounts": [
    {"account_id": 42, "pool_id": "plus-us"}
  ]
}
```

### 生效条件与代理优先级

- 仅 OpenAI OAuth 账号，且**本次宿主出站 Bearer JWT** 的 `https://api.openai.com/auth.chatgpt_plan_type` 精确为 `plus` 时生效。若提供 `Chatgpt-Account-Id`，还须与 token 中的 `chatgpt_account_id` 一致。每次请求重新判断，不按账号永久缓存套餐。
- Pro、Team、Business、Enterprise、Free、未知套餐、过期/格式错误/不带套餐的 token、PAT 等不使用代理池。账号映射或 `extra_headers` 不能单独把这些账号标成 Plus。
- 满足条件并配置映射的 Plus 请求使用所选池，优先于全局 `proxy_mode`（包括 `fixed`/`disabled`）及宿主账号代理；其他请求继续使用原代理策略。WS 范围开关只决定 WS 或 HTTP，不改变 Plus 池的适用条件。
- 套餐识别信任宿主交付的 token 声明快照，不执行额外在线套餐查询或 JWT 签名验证；不应将此选路判断当作鉴权或实时计费套餐证明。上游仍负责验证 OAuth token。

### 最小负载与绑定语义

1. 新 session 在池内选择**本插件当前进行中请求数最少**的节点；并列时优先绑定 session 更少的节点，再轮转打散。相同完整代理 URL 在不同池/账号间共享计数，不是外部代理服务的全局负载监控。
2. 优先使用 header/body 中的稳定 thread 标识区分父/子会话；没有 thread 时使用 session/conversation 标识，再回退到 `prompt_cache_key`。忽略 request/turn ID 和时间戳，不能提供稳定标识的请求按独立会话处理。
3. 同一账号、同一 session 固定出口，不随节点负载变化迁移。已确认完成的 `previous_response_id` 可找回原绑定。未识别的历史响应链不贸然切入池，保留原代理路径。
4. WS、HTTP 直转、首事件前 HTTP 回退及发包前重试共用同一次出口选择；请求结束、取消或失败均释放活跃计数。代理凭据和内部 session 身份参与连接隔离，也隔离 GPT-6.2 响应链缓存；不会把内部标识作为额外请求头发给上游。
5. 移除已绑定节点、修改其 URL/凭据或将账号改绑到其他池，不会把原 session 静默移到另一个出口：后续请求以 `PLUGIN_PLUS_PROXY_POOL`、`RequestSent=false` 失败；已在执行的请求继续完成。请先结束旧会话再修改，或开启新会话。禁用映射后恢复原代理策略。

绑定保存在**插件进程内存**，默认空闲 24 小时到期，上限 65,536 个；未到期/活跃绑定不会为新会话被驱逐，容量不足时显式失败。响应 ID 索引也有界，过旧/被淘汰的链无法据此恢复出口。重启、多实例、宿主 `full` 指纹收敛抹去原会话标识等情况无法保证跨进程/不可见会话的粘性。需要稳定物理 IP 时应选固定或服务商 sticky 代理：同一代理 URL 背后自行轮换 IP 的行为不受插件控制。

配置支持 HTTP、HTTPS、SOCKS5、SOCKS5H；最多 32 个池、每池 128 个节点、总计 1,024 个节点与 1,024 条账号映射。代理 URL 含敏感凭据，请仅在受信任的管理员配置中填写，不在公开日志中粘贴配置。页面「测试」测试的是**已保存配置**，不代表已逐节点探测或验证真实 OpenAI 可用性。

## v0.4.1：GPT-6.2 默认指令缓存兼容（默认关闭）

配置页新增 `gpt62_cache_default_instructions`：仅对最终出站模型名**精确为**
`gpt-6.2-sol` 或 `gpt-6.2-astra` 的普通 Responses 请求生效，其他模型、别名和
后缀均不处理。插件将已知默认指令全文放到可缓存的首条 developer input；
自定义/混合/未知指令保持原样。HTTP、SSE、WS 及 HTTP 回退使用同一规则，不改宿主。

多轮只对已确认成功的响应链去除顶层重复默认，不按 WS 连接去重；未知链保留原文。
开启前请阅读[使用方式、兼容边界和验证说明](docs/GPT-6.2默认指令缓存修复.md)。
本地测试不代表已验证真实上游缓存命中或计费收益。

## v0.3.0 本分支扩展：按账号开启 WS

在还原基础上新增账号级 WS 开关（设计见 `docs/adr/0001-*.md`，术语见
`CONTEXT.md`），**完全在插件内实现，不改宿主**：

- `websocket_scope`: `"all"`（默认，全部 OpenAI OAuth 账号可用 WS，行为同 0.2.2）、
  `"allowlist"`（仅名单内的 OpenAI OAuth 账号）或 `"denylist"`（v0.3.8，名单内账号除外的
  全部 OpenAI OAuth 账号）
- `websocket_accounts`: 账号 ID 数组，含义随模式而定；`allowlist` 模式下空名单 = 无人走 WS
  （fail-closed），`denylist` 模式下空名单 = 全部走 WS；不走 WS 的账号的请求经插件直转（普通 HTTPS）

插件能力本身限定 `openai` 平台、`oauth` 账号类型（`openai.oauth.outbound_transport.v1`），
上述“全部”“名单”均只指 OpenAI OAuth 账号；其他平台或认证类型（如 API Key）的流量
不会进入本插件，写入名单也不生效。
- 在插件配置页（UI）直接编辑；回滚 = 切回 `all` 或禁用插件绑定

注意：新增字段与原版商业二进制**互不兼容**（原版 `DisallowUnknownFields`
会拒收含新字段的配置 JSON），本仓库自此为独立分支。

## 管理端用量记录显示 gWS

配合宿主更新后，`/admin/usage` 的“类型”列可将插件实际使用上游 WS 的新请求显示为 `gWS`。
HTTP 直转与回退保留原类型，宿主原生 WS 仍显示 `WS`，历史记录不变。
此功能需要更新宿主后端、前端并应用数据库迁移，单独更新插件包不会改变页面。
字段语义、部署和验证方法见 [gWS 用量记录说明](docs/usage-gws.md)。

## v0.3.8：默认值调整、配置页显示默认值、排除名单模式

**默认值**改为多任务交错续聊场景的建议值（依据见 [WS 连接池配置笔记](docs/WS连接池配置笔记.md)）：

| 配置页名称 | 字段 | 旧默认值 | 新默认值 |
|---|---|---:|---:|
| 握手超时（秒） | `dial_timeout_seconds` | 10 | **30** |
| 归还后 WS 空闲超时（秒） | `idle_websocket_timeout_seconds` | 90 | **900** |
| 每身份桶空闲 WS | `max_idle_websockets_per_account` | 2 | **4** |

其余默认值不变：首事件超时 30、每次读取超时 900、最大 WS 消息 16777216，默认启用上游
WebSocket v2、勾选首事件前失败回退 HTTP、WS 适用范围为全部 OpenAI OAuth 账号。
`dial_timeout_seconds` 同时约束 HTTP 直转的 TCP 拨号和 WS 请求消息的写入。

- 默认值只作用于配置里没有的字段。宿主保存配置时会写入插件返回的完整配置，**保存过配置的安装
  升级后保留原值**，需要在配置页手动改为新值再保存（v0.3.7 起保存不会中断进行中的请求，改这三项
  也不会退役现有连接）。
- **配置页显示默认值**：宿主对从未保存过配置的安装下发 `{}`，旧配置页的表单没有默认值，复选框
  显示为未勾选、数值为空，与插件实际使用的默认值不符，原样保存还会因超时为 0 被拒。现在表单自带
  与 `Default()` 一致的默认值，`TestUIFormDefaultsMatchDefault` 防止两边漂移。
- 修复配置页的 `hidden` 被 `label { display: block }` 覆盖：名单行、固定代理行此前始终显示。
- **排除名单模式**：`websocket_scope: "denylist"` 时 `websocket_accounts` 中的账号不走 WS、经插件直转，
  其余 OpenAI OAuth 账号全部走 WS；空名单等同 `all`。配置页选“全部 OpenAI OAuth 账号，排除名单内账号”。
  名单变化后，不再走 WS 的账号的连接按 v0.3.7 规则退役，其他账号的连接保留。

## v0.3.7：保存或测试配置不再中断进行中的 WS 响应

宿主的“保存配置”和“测试配置”都会对运行中的插件调用 `ApplyConfig`。此前它沿用原版语义，
无条件关闭全部 WS，包括正在推流的连接：进行中的请求中途断开，客户端收到
`Upstream response stream was interrupted`，配置没改、只点“测试配置”也一样。关闭握手
还在配置写锁内串行执行，上游不回应关闭帧时每条连接要等满 5 秒，期间新请求全部阻塞。

本版改为按需退役连接（退役 = 不再分配给新请求，空闲的立即关闭，在用的跑完当前响应再关闭）：

| 配置变化 | 现有 WS |
|---|---|
| 无变化（测试配置、原样保存） | 全部保留，粘性续聊不受影响 |
| 超时、回退开关、账号名单等不影响已建立连接的字段 | 保留；移出名单的账号的连接退役 |
| `proxy_mode`、`fixed_proxy_url`、`extra_headers`、`max_websocket_message_bytes`、`tcp_keep_alive_seconds` 变化，或关闭 WS | 全部退役 |

- 退役连接上的 `previous_response_id` 续聊无法再路由回原连接，下一轮重新握手。
- 保留的连接立即按新的每桶空闲上限裁剪、按新的空闲超时清理。
- `ApplyConfig` 不再做网络 I/O；归还时的连接关闭也改在后台执行，不再推迟 End 帧或首事件前的 HTTP 回退。
- HTTP 传输池语义不变：保存配置仍会关闭空闲的 HTTP keep-alive 连接，不影响进行中的请求。
- 宿主边界：多实例共享数据库时，其他实例会因配置密文变化重启各自的插件进程（旧进程最多宽限 10 秒），那部分断流属于宿主行为；单实例部署不受影响。

详见 [v0.3.7 修复记录](docs/修复记录-v0.3.7-保存配置不中断活跃WS.md)。

## v0.3.6：明确 WS 范围仅限 OpenAI OAuth 账号（纯文案）

转发行为一直限定 `openai` 平台、`oauth` 账号类型（不符即 `PLUGIN_SCOPE_MISMATCH`），
本版只消除“全部账号”的文案歧义，无任何行为变更：

- 配置页“WS 适用范围”选项改为“全部 OpenAI OAuth 账号 / 仅名单内 OpenAI OAuth 账号”，
  名单输入注明其他类型账号填入不生效；
- README 与 `CONTEXT.md` 术语（WS 范围、账号名单）同步限定范围；
- `WSAccountAllowed`、`eligibleForWebSocket` 注释补充同一前提。

## v0.3.5：多子代理连接隔离与超时边界

修复同账号的多子代理交错请求复用其他会话握手身份的问题：

- 同时识别 `session_id` / `conversation_id` 与连字符形式；两种 HTTP 头独立参与连接身份，不互相覆盖。
- 连接作用域包含 `prompt_cache_key`、模型、服务档位以及 header/body 中的稳定 child thread ID；共享父 session 时仍可区分子代理。`Thread-Id`、`X-Codex-Window-Id` 参与分桶，握手路由提示变化也会隔离。
- 只提取稳定 ID，不整体散列 metadata；turn/request ID、时间戳、JSON 键顺序和输入历史变化不影响同一作用域复用。不改写请求正文或新增上游身份头。
- `previous_response_id` 精确命中原连接时，允许继承续轮省略的 scope 字段；显式冲突仍隔离，普通空闲复用保持完整 scope 匹配。没有任何能区分子代理的稳定身份时，插件无法推断分支。

`idle_websocket_timeout_seconds=90` 只从连接**完成请求并归还池中**开始计时，清理会跳过正在使用的 WS；请求总时长超过 90 秒不会因此断开。首事件前由 `first_event_timeout_seconds` 控制（默认 30 秒），之后每次完整 WS 消息读取由 `event_read_timeout_seconds` 控制（默认 900 秒，0 为不限）；两者均受宿主请求取消影响。v0.3.5 时保存并应用配置仍会关闭全部旧 WS（包括活跃请求），v0.3.7 起已不再中断进行中的响应，见上文。

已覆盖真实 WS 多子代理并发/交错续轮，以及虚拟时钟下的 30 分钟活跃事件流；这些测试确认连接隔离与超时行为，不保证上游 prompt cache 命中比例。

详细修复与部署说明见 [v0.3.5 修复记录](docs/修复记录-v0.3.5-多子代理会话隔离.md)。多任务场景的“每身份桶空闲 WS = 4、空闲超时 = 900 秒”建议及适用条件见 [WS 连接池配置笔记](docs/WS连接池配置笔记.md)。

## v0.3.4：修复 WS 流必然在 `response.created` 处失败（真实根因）

线上报错 `插件传输失败 [PLUGIN_WS_STREAM]: 上游 WebSocket 事件不是有效 JSON`
的根因是**逆向还原错误**，不是上游行为：

- 原版 `parseEvent` 的解码目标（类型元数据 @0x100b87500 确证）是
  `struct{ Type string "json:\"type\""; Response struct{ ID string "json:\"id\"" } "json:\"response\"" }`，
  即 response ID 取自嵌套的 `response.id`；
- 还原版误写成顶层 `Response string`。真实事件的 `response` 是对象，
  `json.Unmarshal` 报类型不匹配，被当成"不是有效 JSON"，**每条 WS 流都在
  `response.created` 处失败**：
  - 有前置消息时 Start 帧已发出 → `PLUGIN_WS_STREAM` 中途断流（线上所见）；
  - `response.created` 是首条消息时 → 首事件前失败、静默回退 HTTP，加速形同虚设；
  - 粘性 response ID 从未取到，续聊无法路由回原连接。
- 原版传给 `encoding/json/v2.Unmarshal` 的唯一选项是 `&jsonopts.DefaultOptionsV1`，
  即源码就是被内联的普通 `json.Unmarshal`，没有特殊解码行为。

v0.3.2/v0.3.3 针对拼接、无 type 文档、BOM 的改动是基于错误归因的防御性
加固，保留但并非根因。本版改动：

| 项 | 说明 |
|---|---|
| `parseEvent` | 按原版结构解码 `response.id`；`response` 形态异常时只取 `type`、不断流 |
| 错误文案 | 附带底层解码错误 + 前 100 字节预览（ASCII 转义） |
| `publicError` | 截断后强制合法 UTF-8，避免错误帧因 proto3 UTF-8 校验被静默丢弃 |
| 测试 | 新增 `forward_test.go`：本地假上游按真实事件形态驱动完整 `Forward` 链路，覆盖线上报错形态与 `previous_response_id` 粘性路由；单测夹具改为真实形态（此前全用 `"response":"resp_1"` 字符串，正是它掩盖了本 bug） |

> 完整排查过程、六个踩坑记录与经验教训见
> [docs/修复记录-v0.3.4-parseEvent类型还原错误.md](docs/修复记录-v0.3.4-parseEvent类型还原错误.md)。

## v0.3.2：对齐 sub2api-bps 原生转发器的流健壮性

线上实测中,WS 请求会以 `upstream_stream_read_error`（"Upstream response
stream was interrupted"）中途断流。当时归因于 v0.2.2 逆向版对几类上游行为
过于严格（v0.3.4 查明真实根因是 `parseEvent` 还原错误，见上）；以下按参考
实现（`sub2api-bps` 宿主内建 WS 转发器,生产验证）做的防御性对齐仍保留：

| 上游行为 | 原版（v0.2.2 逆向） | v0.3.2 |
|---|---|---|
| 多条事件拼接进一条 WS 消息 | 严格 `json.Unmarshal` 报错 → 断流 | 拆分逐条转发（移植 `openai_sse_json_documents.go`） |
| 不带 `type` 的辅助消息 | 报"缺少 type" → 断流 | 跳过、不下发 |
| 裸 `{"type":"error"}` 事件 | 转发后继续等终态 → 挂 300s 断流 | 转发后立即终止,宿主中继转成 `response.failed` |
| 单条事件 > gRPC 默认 4 MiB | `stream.Send` 失败 → 断流 | SSE 帧按 1 MiB 分块,宿主按字节流拼接 |
| 终态事件后仍有尾随文档 | 不可见（终态即停） | 流正常收尾,但连接标记损坏不回池 |
| 事件间静默 5 分钟 | `event_read_timeout` 默认 300 掐断 | 默认提到 900（对齐参考实现 15 分钟读超时） |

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
