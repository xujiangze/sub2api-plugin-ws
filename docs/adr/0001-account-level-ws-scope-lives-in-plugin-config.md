# 账号级 WS 开关放在插件配置，不改宿主路由

---
status: accepted
date: 2026-11-10
---

要实现"按账号开启 WS 模式"且能安全上生产，我们决定把账号粒度做在**插件层**
（插件配置新增 `websocket_scope` + `websocket_accounts`，请求到达时按
`ForwardRequestStart.account_id` 查名单决定 WS 模式或直转，参考 state-kit
插件的先例），宿主 binding 的 rollout 保持 100%。**不改任何宿主代码**——
本项目是一个插件，账号级开关完全在插件仓库内实现。

**Considered Options**（均被否决）:

- **宿主路由层加账号名单**（binding 表加 `account_ids` 列 + admin API + 前端表单）：
  隔离最彻底（名单外账号完全不进插件进程），但要求宿主 DB 迁移和管理面改动，
  对官方镜像部署是 ~200 行的长期 fork 负担，与"只写插件"的约束冲突。
- **宿主崩溃兜底开关**（`plugins.fallback_to_builtin_on_error`，插件进程不可用
  时宿主改走内置路径）：同样是宿主改动，被否决。插件进程崩溃的既定处置是
  运维动作：后台禁用插件绑定，全员立刻回宿主内置路径（宿主现有行为，无需代码）。
- **零代码桶值技巧**（挑 `fmix64(账号ID)%100==0` 的账号 + rollout 1%）：
  立即可用但命中的是"桶"不是"名单"，运维不可交接。
- **插件经宿主账号目录（HostServices ListAccounts）读账号 extra config**：
  依赖账号模型字段语义，且要求插件实现 InitHostServices；对单一开关过度设计。

**Consequences**:

- 名单外账号的流量仍经过插件进程（直转路径），插件进程崩溃影响全部 OAuth
  账号，恢复手段是禁用插件绑定（即时生效）——这是接受"多一跳 + 单点进程"
  换取宿主零改动的显式权衡。
- 配置 schema 相对原版商业二进制新增字段，且原版 `DisallowUnknownFields`：
  带新字段的配置 JSON 回填原版插件会校验失败。本还原插件自此视为独立分支，
  版本号从 0.2.2 升 0.3.0。
- `openai.oauth.outbound_transport.v1` 能力宿主侧互斥：本插件与任何同能力
  插件（含 state-kit）不能同时启用，属宿主既有约束，非本决策引入。
- `websocket_scope: "all"` 保持既有行为（默认值），存量配置无需迁移；
  `allowlist` 模式下空名单 = 无人走 WS（fail-closed）。
