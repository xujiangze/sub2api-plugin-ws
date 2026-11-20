# OpenAI WS-SSE Accelerator Plugin

运行在 sub2api 宿主之外的 OpenAI OAuth 出站传输插件上下文，负责上游连接池、WS-to-SSE 协议桥接、HTTP 直转与请求出口一致性。

## Language

**WS 范围名单（WebSocket Scope）**:
插件层的账号级策略，决定 OpenAI OAuth 账号的流式请求走 WebSocket 加速桥还是 HTTP 直转。
_Avoid_: 宿主灰度名单、路由白名单

**实际出口（Effective Egress）**:
插件按自身代理模式解析后最终用于对外建连的网络出口路径（账号代理、固定代理或直连），可能不同于宿主记录的账号代理。
_Avoid_: 账号代理（指代插件真实出站路径时）、上游代理

**请求时区绑定（Request Timezone Binding）**:
将出站 OpenAI 请求中客户端已声明的时区信息对齐到目标 IANA 时区的行为；仅替换已有声明，不编造缺失字段。
_Avoid_: 时区注入、时区伪造、语言地区改写

**时区模式（Timezone Mode）**:
插件执行请求时区绑定的策略档位，包含关闭、跟随实际出口自动识别、以及插件级固定时区三种形态。
_Avoid_: 账号手动时区（宿主侧按账号维度的独立配置）

**出口时区探测（Egress Timezone Probe）**:
经由实际出口向地理时区查询端点发起的出口归属识别；探测失败或结果不在合法 IANA 目录内时静默保留原请求。
_Avoid_: 代理测速、仅返回 IP 的连通性探活

**连接钉定时区（Connection-Pinned Timezone）**:
WebSocket 长连接在建立时依据实际出口确定的时区，在该连接的整个复用生命周期内保持不变，确保握手与后续对话轮次一致。
_Avoid_: 全局会话时区、按轮次漂移时区

**已发包标记（Request Sent）**:
插件向宿主上报传输错误时关于请求字节是否可能已发往上游的契约信号；为真时宿主不得执行代理回退或账号故障转移。
_Avoid_: 传输失败、可重试错误
