# pkg/pluginapi/v1 — 来源说明

本目录文件**不是逆向还原产物**，而是从 sub2api 开源仓库原样取得的公开插件协议契约
（LGPL-3.0，https://github.com/Wei-Shaw/sub2api ，路径 `backend/pkg/pluginapi/v1/`）。

- `plugin.proto` — TransportPlugin/HostService gRPC 服务定义
- `plugin.pb.go` / `plugin_grpc.pb.go` — 官方生成代码（未修改）
- `runtime.go` — go-plugin 握手常量与 Serve 引导（未修改）

闭源插件 `openai-ws-sse-accelerator.s2plugin` 的二进制正是链接这套契约编译的
（构建信息：`github.com/Wei-Shaw/sub2api`，go1.27.0，rev 86f93c2）。本项目其余目录
（cmd/、internal/）是基于该二进制的反汇编逆向还原，见根目录 REVERSE_ENGINEERING.md。
