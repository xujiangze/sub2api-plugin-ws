# GPT-6.2 默认指令缓存兼容

## 开启与范围

配置页 **GPT-6.2 指令缓存 → 修复默认指令缓存**，默认关闭。对应 JSON：

```json
{"gpt62_cache_default_instructions": true}
```

只匹配**最终出站请求体**中以下两个精确模型名：

- `gpt-6.2-sol`
- `gpt-6.2-astra`

大小写变体、前后空格、供应商前缀、日期/effort 后缀、别名、其他模型及缺失模型全部跳过。这里不扩展模型映射；宿主如果已将别名映射成这两个精确名称，则按最终名称处理。

仅处理实际进入本插件的 OpenAI OAuth 普通 `POST …/responses` 请求，覆盖 HTTP 非流式、HTTP SSE、WS 和 WS 首事件前的 HTTP 回退。不依赖 WS 开关或 WS 名单；不进入插件的请求不受影响。`/responses/compact`、图片及其他接口不处理。

## 具体改动

GPT-6.2 顶层 `instructions` 是本轮指令，即使重复也按未缓存输入计费。这个功能仅将**已知默认提示词全文**移动到可缓存的 `input` 开头 `developer` 消息，顶层保留 `instructions: ""`。

```text
宿主补默认指令
    ↓
插件识别：精确模型 + 已知默认全文 + 可支持的请求形态
    ├─ 不符合 → 原样转发
    └─ 符合
         ├─ 无 previous_response_id → 放在 input 开头，已有相同首消息则不重复放
         └─ 有 previous_response_id → 仅已确认响应链清除顶层副本，不向 delta 追加
    ↓
沿用原 HTTP / WS / fallback 发送方式
```

其他输入项顺序、工具输出、usage、账单字段和返回内容不改。原有 HTTP 长度检查、安全重试、RequestSent、WS 回退边界保持不变。

### 识别边界

默认指令采用精确 SHA-256 指纹，与参考宿主 `8678e88f4dfb6bfb718993db8a2a15b4a6af8282` 的 `model_messages.instructions_template` 解码、宿主 `TrimSpace` 后的结果匹配；不按关键词、长度、前缀、双换行或模糊空白匹配。

| 模型 | UTF-8 字节 | SHA-256 |
|---|---:|---|
| `gpt-6.2-sol` | 27768 | `fe5b2de478b7122e403f936d5994a8bb08e104281c9604ac5cd3391f4886cea5` |
| `gpt-6.2-astra` | 27326 | `352874c1758867ea0bdc2dabd3362df33342ba24d46bac360b4ad7bc9f1a42f8` |

插件接口没有指令来源标志。**用户显式提交与默认完全相同的全文也会按默认处理**；启用开关即接受此限定规则。自定义、`system + 默认` 混合文本、未知/更新后的模板、空白变化均不匹配，不会被猜测搬迁。新增模板必须重新核实来源、更新指纹和测试样本，不能自动放宽规则。

`input` 必须是受支持项目组成的显式数组；不把字符串/null 强制转换成消息。重复 JSON 字段、无效 UTF-8、过深/异常结构、未知 input 项、`item_reference`、`compaction`、`conversation`、`context_management`、自动截断等保守跳过。请求原本非法时仍交给既有转发/上游校验，不由兼容功能修复。

## 多轮与资源边界

- 插件只记录已成功完成的响应 ID，连同账号、上游 URL/实际 Host/认证/实际代理的摘要、模型、会话/thread/cache-key/服务档位的作用域摘要；不保存原始凭据、prompt 或完整对话。实际代理摘要取自已取得的 HTTP transport 或 WS 连接，而非可能过期的配置快照。
- HTTP 与 WS 的实际 Host 不同时不共享响应证明。发生重定向的 HTTP 响应不登记；经过握手重定向的 WS 连接（包括后续复用）跳过本功能。原有重定向转发行为不变。
- 精确 `previous_response_id` 是响应链引用，不根据连接是否复用、同一账号或相同 cache key 猜测已注入。
- JSON 响应须干净读到 EOF、HTTP 200、无上游重定向；SSE/WS 须有明确成功终态与嵌套 `status: "completed"`、完整 ID。若已观察到 created/in_progress ID，终态 ID 必须一致。有响应 model 时也校验模型。
- 失败、不完整、截断、异常字段、重复 key、ID 冲突、显式 compaction 或超过观察上限：只放弃记录，不改变上游响应字节、不制造重放。
- 默认最多 **4096** 条响应记录，**30 分钟**有效期，LRU 淘汰；ID 有长度限制，上游/作用域仅固定长度摘要。HTTP JSON 与 SSE 单事件观察均为 **1 MiB** 上限，不累计整条 SSE 对话。
- 未知/过期 previous、插件重启、身份或模型变化、部分字段省略导致作用域不匹配：保留原请求，可能暂时仍有未缓存默认开销，但不会冒险删除指令或再 prepend 到 delta。
- 当前只跟踪本功能实际迁移/去重的请求。中间一轮改用空白或自定义 instructions 后，下一轮新 response ID 可能未被记录，此时也原样转发。
- 开关切换会启用新的记录实例；在途请求保留原配置与原实例，不打断响应，也无法重新填充新一代记录。原样保存/测试配置不清空记录。
- 对宿主重建的全量历史，每次按实际 input 的首消息去重；不能仅因“同一会话之前处理过”省略本轮需要重放的前缀。

## 预期收益与注意事项

- 目标是让稳定默认指令具备缓存复用条件；不保证每次命中、不承诺具体节费比例。
- 总 `input_tokens` 不一定减少，主要是后续命中时更多 token 计入 `cached_tokens`。本功能不删除不同内容的默认指令与客户端提示词，也不改宿主计费。
- 移动指令会改变其上下文位置和持续范围，输出效果可能变化；建议先在新会话中开启观察。开启/关闭或修改模板可能改变前缀，已有会话可能需要重新建立缓存。
- 配置页“测试配置”是传输测试，不是 prompt-cache 命中率测试。
- 回退只需关闭该开关；已经发送到上游历史中的 developer 消息无法被插件撤回，若要恢复旧的会话指令布局请开始新会话。降级到不认识新配置字段的旧插件前，须删除配置中的 `gpt62_cache_default_instructions`。

## 验证

离线测试通过本地 HTTP 代理和 WebSocket 上游捕获真实出站体，覆盖两个模型、HTTP/SSE/WS/fallback、连续三轮、非目标模型与关闭开关原样、失败响应不登记、身份隔离、配置在途切换、长度校验、时区改写兼容。另有核心有界状态测试、race 与请求/分片 fuzz 测试。

本轮**未调用真实 OpenAI/Codex 上游，未验证真实缓存命中或账单**。后续若做真实 A/B，应固定模型、账号、提示词、工具定义与缓存键，对比多轮 `usage.input_tokens_details.cached_tokens`、首字延迟和实际计费，且需单独授权上游调用。

来源：[Issue #8930](https://github.com/Wei-Shaw/sub2api/issues/8930)、[OpenAI Keep the prefix unchanged](https://developers.openai.com/api/docs/guides/keep-prefix-unchanged)、[Prompt caching](https://developers.openai.com/api/docs/guides/prompt-caching)。此前的[调研笔记](GPT-6.2-instructions缓存与纯插件可行性调研.md)记录的是实现前快照；本说明对应新增实现。
