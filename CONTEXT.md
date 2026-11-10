# sub2api_plugin — openai-ws-sse-accelerator

对 sub2api 宿主的 OpenAI OAuth 出站传输插件的逆向还原与二次开发：把流式
Responses 请求转成上游 WebSocket 以降低首字延迟。本文件只收录本上下文特有的
术语，不收录通用工程概念。

## Language

### 传输与路径

**WS 模式（WS transport）**:
账号的流式 `/responses` 请求经上游 WebSocket v2 通道转发的工作模式。
_Avoid_: WebSocket 加速（口语可用，文档不用）、VIP 通道

**直转（passthrough）**:
插件把请求按普通 HTTPS 原样转发给上游、不启用 WS 通道的路径。
_Avoid_: 回退（回退专指 WS 失败后的重发行为，见下）

**宿主内置路径（builtin upstream）**:
宿主自身不经过任何插件进程的出站 HTTP 转发路径。插件故障时账号的最终退路。
_Avoid_: 默认路径、原生路径

**首事件回退（first-event fallback）**:
WS 请求在收到首个上游事件之前失败时，插件透明改走直转并重发请求的既有机制。
只在首事件前发生；重发窗口存在重复执行的可能。

**崩溃兜底（crash fallback）**:
宿主侧可配置开关：插件进程不可用时改走宿主内置路径而不是向客户端报错。
与首事件回退分属两层，不可混用同一词。
_Avoid_: 自动回退（未指明层次）

### 账号粒度

**WS 范围（websocket scope）**:
插件配置中声明哪些账号可用 WS 模式的开关：`all`（全部）或 `allowlist`（仅名单）。
_Avoid_: 灰度开关（灰度是手段不是字段名）

**账号名单（allowlist）**:
`websocket_accounts` 中显式列出、允许使用 WS 模式的宿主账号 ID 集合。
名单语义是排他的：`allowlist` 模式下不在名单内的账号一律直转。
_Avoid_: 白名单（中英混排不统一）、灰度名单

### 层次

**路由层（routing layer）**:
宿主决定某账号的流量是否进入插件进程的层（binding + rollout 分桶）。
本项目的决策：不在这一层做账号粒度。

**插件层（plugin layer）**:
插件在已进入的流量内部决定各账号走 WS 模式还是直转的层。
账号粒度（WS 范围 + 账号名单）实现于这一层。

**能力（capability）**:
插件向宿主声明的出站传输接口（`openai.oauth.outbound_transport.v1`）。
宿主约束同一能力同时只能有一个启用的插件：绑定即互斥。
