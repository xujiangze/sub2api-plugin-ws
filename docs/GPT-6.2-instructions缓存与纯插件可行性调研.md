# GPT-6.2 instructions 缓存与纯插件可行性调研

> 2026-11-22；只研究，不实现。结论仅针对下述本地快照，不代表上游最新分支或所有部署。
>
> 插件 `/Users/xujiangze/go/src/sub2api-plugin-ws`：`e2d5f652f036616a8592944db30fd45aa2592a4f`，manifest v0.4.0。
> 参考宿主 `/Users/xujiangze/go/src/sub2api-bps/sub2api`：已确认存在，`8678e88f4dfb6bfb718993db8a2a15b4a6af8282`，调研开始时无工作区变更。
> 已检查插件祖先目录与两仓库的 AGENTS.md / CLAUDE.md，未发现适用文件；沿用已有 `docs/` 调研笔记约定。插件原有未跟踪 `.DS_Store`、`.h2probe/`、`dist/` 均未触碰。

## 1. 结论

**可以通过修改本插件，在其真正接管的最终出站请求中修正“可安全识别的稳定默认指令”的位置；不需要为这部分改宿主或扩展协议。但当前插件尚未实现此功能，也不能承诺纯插件一键解决所有账号、入口及多轮续链。**

- 插件不是只能换连接的黑盒：`TransportPlugin.Forward` 收到完整最终请求体，并自行执行 WS `Write(payload)` 或 HTTP `client.Do(request)`，因而可以实际改写顶层 `instructions` 和 `input`。[P1–P3、H3]
- 插件收到 body 时，宿主的默认注入、system 处理、模型映射已经执行；若在此最终边界改写，**该次插件出站之后没有宿主再加工请求、重新补默认**。这与在客户端/宿主早期 hook 清空 instructions 不同：后者会被宿主继续视为空并补回。[H1–H3]
- 但是最终 body 和 v1 元数据**没有“这段是网关合成默认”的来源标志**。用户显式传入与默认完全相同的字符串，与宿主自动注入后的结果不可区分。只能用“固定宿主版本的已知默认全文/摘要 + 管理员明确 opt-in”限定规则，不能声称自动可靠识别全部默认。[P1、H1]
- 连接复用没有改变这两个 JSON 字段的位置，所以不能自行解决 GPT-6.2 顶层 instructions 按 uncached input 计费的问题。[O1、P2、P4]

## 2. 一手问题与缓存语义

[Issue #8930](https://github.com/Wei-Shaw/sub2api/issues/8930) 的正文提出稳定 Codex base prompt 不应继续放在 GPT-6.2 顶层 instructions。本轮通过 GitHub API 读取了正文和 timeline；**没有把评论、关联 PR 的标题或“已合并”状态当作本地已经修复的证据**。

OpenAI 官方 [Keep the prefix unchanged](https://developers.openai.com/api/docs/guides/keep-prefix-unchanged)（父 agent 本轮实际读取，页面亦有 `/zh-Hans/` 本地化版本）明确写道：

> “Put reusable instructions in the first developer message in input...”
>
> “For models starting with GPT-6.2, use top-level instructions for turn-scoped developer messages. The API appends these messages after input and bills their tokens at the uncached input rate.”

同页说明缓存从前缀开始匹配，改动前缀会减少复用，建议 append-only；compaction 有单独规则，不能直接套用普通生成请求的搬迁策略。[O1]

官方 [Prompt caching](https://developers.openai.com/api/docs/guides/prompt-caching)（父 agent 本轮实际读取）进一步说明：GPT-6.2 的顶层 instructions 即使每轮内容完全相同、或其他部分已命中缓存，这部分仍按 uncached 计费；previous_response_id 可延续 developer input 历史，但不会自动沿用上轮顶层 instructions；同一会话不保证缓存命中。[O2]

三层必须分开：

| 层 | 当前相关代码/语义 | 不等于什么 |
| --- | --- | --- |
| Prompt cache | 上游对相同稳定前缀的匹配及实际 usage/billing；将稳定指令放入首个 developer input 只是满足可缓存布局 | 不等于必命中，也不等于已经验证节省 |
| HTTP transport / WS pool | 缓存 HTTP client/transport、复用已建立 WS，减少拨号/握手成本 | 不存模型 KV，不会把顶层 instructions 自动变成缓存前缀 |
| previous_response_id / WS 会话关联 | response ID 粘性、模型/thread/cache-key 身份隔离，尽量找到对应连接/上下文 | 不等于 top-level instructions 会继承或不计费，也不是 prompt cache 的保证 |

本轮无真实账号请求、缓存命中率或账单 A/B 测试；不宣称 guaranteed billing savings。

## 3. 插件入口、数据契约与现有行为

入口 `main → pluginv1.Serve(pluginserver.New())`；manifest 和 GetInfo 只声明 `openai.oauth.outbound_transport.v1`，平台 OpenAI、类型 OAuth。[P1]

宿主 binding/rollout 先决定账号是否进入插件；插件再按 `websocket_enabled`、账号 WS scope、POST、路径末尾 `/responses`、最终 body 的 `stream:true` 决定是否转 WS。`/responses/compact` 不符合 WS 条件；WS 名单之外的 OAuth 请求不是绕过插件，而是在插件里走 HTTP 直转。[P2、H3]

```text
宿主最终 http.Request
  → PluginManager.RoundTripOpenAIOAuth
  → gRPC Start（URL/头/账号/长度）+ BodyChunk + BodyEnd
  → Server.Forward 完整收 body
      ├─ eligible → prepareWebSocketPayload → lease.Write → 上游 WS
      │               现只删 background、加 type=response.create、提取 previous_response_id
      │               上游事件包装为 SSE 返回宿主
      └─ 不 eligible / 首事件前失败 → forwardHTTP → http.Client.Do
```

这里没有“返回改写 body 后由宿主再发”的通用钩子。Forward 的返回流是 **HTTP 响应**；要生效，改写结果必须赋给实际发送的 payload / request.Body。当前时区功能已经给出真实先例：WS 改写 `payload` 后写出；HTTP 同时更新 Body、GetBody、ContentLength 并删除旧 Content-Length。[P3]

**若新增迁移只写在 `prepareWebSocketPayload` 内，HTTP 直转及首事件 fallback 仍使用 Forward 保存的原始 body，会遗漏修复。** 合理位置是 Forward 收完整体后、WS/HTTP 分流前的共用改写，并正确维护长度与重试 body；这是未来实现建议，本轮没有改动。[P2–P3]

当前已存在的“相关处理”仅包括：

- transport/client 池、WS 池、response ID 粘性与 RequestScope；`prompt_cache_key` 参与连接身份隔离，而非实现 prompt cache。[P4]
- v0.4.0 的时区 input/tools 改写；它不处理 instructions 或 system/developer。[P3]
- 未发现 GPT-6.2 指令迁移、默认指令去重、缓存 token/收费策略；`Cache-Control:no-cache` 是合成 SSE 响应头，不是上游模型缓存开关。[P2–P4]

## 4. 宿主的确切先后与重复来源

### 常规 Responses OAuth 路径

1. handler 先将 channel mapping 的模型写进传给 `Forward` 的 body（`openai_gateway_handler.go:925`）。
2. `Forward` 在分支选择后，`resolveOpenAIForwardMappedModels` 解析账号级 billing/upstream model；compact 还可替换 fallback model。**在 system 提升之前**，若顶层 instructions 缺失/非字符串/空白，先用最终 upstreamModel 对应的 `defaultCodexSynthInstructions` 填充，再写 model patch（`openai_gateway_forward.go:617–637`）。[H1]
3. `applyCodexOAuthTransformWithOptions`：compatibility/tools 处理 → 提取 system → `applyInstructions` 补空默认 → input 过滤（`openai_codex_transform.go:275–330`）。普通 Responses 纯文本 system 默认会被无损提升后删除；`text.format.type=json_object` 则保留 developer 副本；mixed/不能无损提升的 system 改成 developer 保留（`openai_gateway_forward.go:751–778`；`openai_codex_transform.go:1298–1350`）。[H1–H2]
4. 身份/cache-key 等处理及序列化 → buildUpstreamRequest → doOpenAIUpstream → 最终 egress attempt → 插件 → 上游。[H3]

**重要纠偏：当前快照的 `extractSystemMessagesFromInput` 实际只匹配 `role=="system"`，不会把本已是 developer 的 input 再镜像。** issue 正文的“system/developer”不能照抄成当前源码事实。`extractPromptLikeInstructionsFromInput` 虽可读取两种角色，但该段不等同于正在执行的 system 提升函数。[H2]

因此当前快照有这些重复/不可缓存来源：

- 客户端已把稳定 base prompt 放在 developer input，顶层留空，宿主仍会再合成顶层默认；“客户端先搬好”不阻止默认注入。
- 原 input 含 system 且顶层空：早期先补默认，随后把提取的 system 文字前置到默认之前，形成组合 instructions；不能只匹配“全文等于默认”覆盖此组合。
- JSON object / mixed system 保留 developer 的分支，instructions 中还可能有同内容副本；其他普通纯文本 system 分支会删掉原 input，不能假设总有可去重的副本。
- `isInstructionsEmpty` 将 missing、nil、非字符串、空串和空白均视为空；`" "` 不是可靠防重注入手段。GPT-6.1 Sol 特例返回空默认，GPT-6.2 不适用此特例。[H2]

### 早期钩子与晚期钩子

如果早期把所有 instructions 改为 developer input 并清空顶层，上述第 2/3 步仍可能补默认；若又把 system 放回 input，还可能再被提升。最终插件边界已经在这些步骤之后，**对该次真正经插件的上游发送没有这类晚期再注入**。但宿主若发起重试/下一轮，会从宿主持有的 body 再走一次插件；插件局部改写不会自动写回宿主的会话历史，所以迁移必须幂等、不能只记“这一连接已经搬过”。[P1、H1–H3、H5]

## 5. 实际覆盖边界

| 路径/账号 | 当前快照可核实的结论 |
| --- | --- |
| 命中 binding/rollout 的 OpenAI OAuth Responses | 最终 egress 未命中排除条件时，插件能读改完整 body；WS scope 只是 WS/HTTP 选择，不是 body 改写能力边界 |
| 插件普通 HTTP/SSE 直转、关闭 WS/不在 WS 名单、插件首事件 fallback | 仍在同一 Forward；共用改写可覆盖，单独改 WS payload 不覆盖 |
| 客户端原生 WS 入口 | 命中 `ShouldRouteOpenAIOAuth` 时宿主强制 HTTP bridge，逐 turn 经 bridge 调用，再进入 HTTP 出站链；并非插件直接接受原生 WS 帧。未命中插件的原生 WS/ctx_pool 不受本插件修改控制 [H4–H5] |
| 宿主 Responses passthrough | 不是“必绕插件”：`forwardOpenAIPassthrough` 最终也调用 doOpenAIUpstream。它在上游前另有 instructions 校验/默认与 OAuth normalize；被宿主提前拒绝的请求到不了插件。插件修改无法取消宿主前置拒绝 [H6] |
| API Key、其他平台 | manager 和插件双重限定 OpenAI OAuth；不覆盖 [P1–P2、H3] |
| request proxy、AuthConnectionID、bound Codex ticket | 最终 `doOpenAIProxyAttempt` 明确绕过插件；SIWC 也有独立直发路径。不能仅据账号是 OAuth 或 ShouldRoute 为真推定覆盖 [H3] |
| `/responses/compact` | 插件不转 WS，可经过插件 HTTP；但普通指令迁移不应默认应用到 compact。宿主有单独模型/请求形态处理，需专门策略验证 [P2、H1] |
| Messages 兼容入口 | 已定位其 `SkipDefaultInstructions:true`、随后应用 forced template、ensure 字符串 instructions、最终 doOpenAIUpstream（`openai_gateway_messages.go:272–302,488,630–639`）。这条路径不应误当普通 Responses 默认规则；是否迁移 forced/custom 内容需明确策略 |
| Chat Completions 兼容入口、Prism/BPS 等适配器 | 本轮未完整追踪其所有转换/旁路；不将其列入推荐保证范围。若最终落入同一 OAuth Responses 出站理论上可见，但这不是已验证全覆盖 |

强制 Codex template 不能一概说“所有路径最后都会注入”：本轮确实定位到的是 Messages 路径的 transform 后模板调用，普通 Responses 主链不能据配置名推定同样执行。无论模板何时执行，经插件的最终 body 包含其结果，但没有来源/稳定性标志。

## 6. 最小可行方案与必须解决的风险

### 推荐分阶段，而非任意搬迁

1. **先做显式 opt-in 的保守试点**：只接管确认会经插件的 OpenAI OAuth Responses 普通生成请求；根据**最终 body 的模型**允许已知 GPT-6.2 Sol/Astra，排除 compact、未知 alias、非字符串 instructions、来源不明的组合/模板。保留非空显式 turn-scoped instructions 原位，不能全部搬走。
2. 默认识别用“与所支持宿主版本的模型专属默认全文完全相同（或其精确摘要）”，禁止 `You are Codex` 前缀、contains、长度等模糊猜测。规则仍须管理员承认 exact-match 也无法证明来源；要完全可靠，需要客户端/宿主提供可信 provenance 或显式配置约定。宿主默认来自模型 descriptor/template，不是统一短字符串（`openai/constants.go:148–205`）。
3. **首轮/已确认完整无状态 input** 可把已识别稳定默认放在第一个 developer message 前缀位置；若该处已有完全相同内容，应去掉顶层副本而不再追加。保持原有 input 顺序、工具/非文本项与消息角色；不要创建 system。空顶层字段/删除字段的上游兼容性需实测，而不是用空白绕宿主。
4. 新函数放在插件共用出站边界、对相同 body 二次处理结果不变，同时覆盖 HTTP/WS/fallback。改写长度必须同步；不能只修改临时 JSON map 后丢掉返回 body。

### 首轮策略不是多轮问题的完整解

- `previous_response_id` 请求可能只携带 delta；每次把默认再 prepend 到 delta，会将本应稳定的前缀变成反复追加的 developer 消息。反过来只在首轮搬、后续完全跳过，会让宿主每轮重新注入的顶层默认继续存在。
- 没有 previous_response_id **不自动证明是会话第一轮或完整无状态 input**。宿主 HTTP bridge 会在自己重建的 replay input 上逐 turn 发送；它保存的是插件改写前的 input/输出历史，插件新增的 prefix 不会自动进入宿主 replay 状态。[H5]
- 插件当前 sticky 只映射 response→连接，不存“哪个响应链已注入哪版指令”，也不存完整历史。sticky 未命中/连接在用/退役后可能走其他空闲连接或新拨号；因此不能把“连接还在”当去重状态或完整上下文证明。[P4]
- 多轮完整方案需另行设计并验证：按可信账号 + thread/会话身份 + previous response 链记录指令版本/存在性，明确完整 replay 与 delta 的协议含义，考虑模型切换、失败未提交、HTTP fallback、断连重建和插件重启。不能只按连接/账号/`prompt_cache_key` 存一个布尔值。
- 模型别名应尊重宿主已完成的 channel/账号映射及 canonicalization；不是按原始客户端模型 `HasPrefix("gpt-6.2")` 猜。当前 helper 只识别若干发布名及 effort/compact 后缀，不代表所有未来 GPT-6.x 都安全支持（`openai/constants.go:107–145,226–242`）。

**建议对外结论：纯插件可修复“它实际接管且可安全识别稳定指令”的范围；当前未实现；可先用严格 opt-in 的无状态/首轮试点验证。但要彻底解决 previous/delta 多轮的重复默认，必须先设计会话级幂等与恢复，不能拿 WS 连接复用替代该设计。**

## 7. 源码证据索引

以下路径和行号均指上述当前快照；仓库更新后应重新核对。

- **P1 — 入口/契约/能力**：`/Users/xujiangze/go/src/sub2api-plugin-ws/cmd/openai-ws-sse-accelerator/main.go:7–9`；`/Users/xujiangze/go/src/sub2api-plugin-ws/manifest.json:17–23`；`/Users/xujiangze/go/src/sub2api-plugin-ws/pkg/pluginapi/v1/plugin.proto:6–18,99–150`。Start 没有客户端原始 body、turn 类型或默认指令 provenance 字段。
- **P2 — 分流与原 body fallback**：`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/pluginserver/server.go:168–206,218–287`。完整收体、OAuth 校验、WS 资格与 payload 改写。
- **P3 — 真正出站改写**：`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/pluginserver/server.go:396–420,552–600,683–723`；`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/timezone/rewrite.go:258–303`。WS payload / HTTP Body、GetBody、ContentLength 的时区改写先例。
- **P4 — 连接池而非 prompt cache**：`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/wsbridge/pool.go:147–256`；`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/wsbridge/scope.go:7–44`；`/Users/xujiangze/go/src/sub2api-plugin-ws/internal/pluginserver/scope.go:10–35`。model/tier/cache/thread 摘要与 previous 粘性。
- **H1 — 预注入、映射、transform 调用**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/handler/openai_gateway_handler.go:925`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_gateway_forward.go:617–637,738–778,1448–1485`。
- **H2 — system 与默认规则**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_codex_transform.go:275–330,1298–1350,1404–1417,1489–1517`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/pkg/openai/constants.go:148–205,226–242`。
- **H3 — 最终宿主边界及绕过条件**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/plugin_manager.go:949–997`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/plugin_runtime.go:274–354,390–413`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_plugin_transport.go:67–99,148–150`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_proxy_runtime_fallback.go:131–175`。
- **H4 — 原生 WS 被导入 HTTP bridge**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_ws_forwarder_ingress.go:690–691,1342–1355,1498–1520`。
- **H5 — bridge 多轮 replay**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_ws_forwarder_ingress.go:1366–1375,1441–1483,1578–1594,1608–1632`。
- **H6 — passthrough 与 Messages 独立规则**：`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_gateway_passthrough.go:155–188,403–418`；`/Users/xujiangze/go/src/sub2api-bps/sub2api/backend/internal/service/openai_gateway_messages.go:272–302,488,630–639`（Messages 已定位调用锚点，未完整审计所有转换细节）。
- **O1 — 上游官方缓存语义**：https://developers.openai.com/api/docs/guides/keep-prefix-unchanged 。
- **O2 — 上游官方 prompt cache 与指令延续语义**：https://developers.openai.com/api/docs/guides/prompt-caching 。

关联 PR 的存在已由 issue timeline 核实：[Wei-Shaw/sub2api #8985](https://github.com/Wei-Shaw/sub2api/pull/8985)、[#9014](https://github.com/Wei-Shaw/sub2api/pull/9014)、[kiss-kedaya/sub2api #412](https://github.com/kiss-kedaya/sub2api/pull/412)。本轮以本地可行性为主，**未逐份审阅这些 PR 的 diff，因此不据它们推断本地实现、效果或正确性**。

## 8. 本轮交付边界

只新增本调研笔记；不修改源代码、配置、manifest、测试或既有笔记，不构建、不提交。没有通过真实上游验证空 instructions 接受性、缓存 usage 或费用，亦没有声称完成实现。
