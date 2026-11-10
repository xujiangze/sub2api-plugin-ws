// e2e 对比 harness：用 go-plugin 客户端分别拉起「原版」与「还原版」插件二进制，
// 通过 gRPC 调用配置面 RPC，逐字节对比响应。
package main

import (
	"fmt"
	
	"time"

	hclog "github.com/hashicorp/go-hclog"
	hcplugin "github.com/hashicorp/go-plugin"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

func probe(name, bin string) {
	fmt.Printf("\n================ %s (%s) ================\n", name, bin)
	client := hcplugin.NewClient(&hcplugin.ClientConfig{
		HandshakeConfig: pluginv1.HandshakeConfig,
		Plugins:         pluginv1.ClientPluginMap(),
		Cmd:             cmdOf(bin),
		Logger:          hclog.New(&hclog.LoggerOptions{Level: hclog.Error}),
		StartTimeout:    10 * time.Second,
		AllowedProtocols: []hcplugin.Protocol{hcplugin.ProtocolGRPC},
	})
	defer client.Kill()

	raw, err := dispense(client)
	if err != nil {
		fmt.Println("Dispense FAIL:", err)
		return
	}
	rpcClient := raw
	if err != nil {
		fmt.Println("Dispense FAIL:", err)
		return
	}
	tc := rpcClient.(*pluginv1.TransportClient)

	ctx, cancel := timeoutCtx()
	defer cancel()

	info, err := tc.GetInfo(ctx, &pluginv1.GetInfoRequest{})
	fmt.Printf("GetInfo    → %+v err=%v\n", info, err)

	ctx2, cancel2 := timeoutCtx()
	defer cancel2()
	health, err := tc.Health(ctx2, &pluginv1.HealthRequest{})
	fmt.Printf("Health     → %+v err=%v\n", health, err)

	// 空配置 → 默认值归一化
	ctx3, cancel3 := timeoutCtx()
	defer cancel3()
	vc, err := tc.ValidateConfig(ctx3, &pluginv1.ValidateConfigRequest{ConfigJson: nil})
	fmt.Printf("Validate(empty) → valid=%v msg=%q err=%v\n", vc.GetValid(), vc.GetMessage(), err)
	fmt.Printf("  normalized: %s\n", vc.GetNormalizedConfigJson())

	// 非法配置（dial=9999 超上限）
	ctx4, cancel4 := timeoutCtx()
	defer cancel4()
	vc2, err := tc.ValidateConfig(ctx4, &pluginv1.ValidateConfigRequest{ConfigJson: []byte(`{"dial_timeout_seconds":9999}`)})
	fmt.Printf("Validate(bad)   → valid=%v msg=%q err=%v\n", vc2.GetValid(), vc2.GetMessage(), err)

	// 未知字段
	ctx5, cancel5 := timeoutCtx()
	defer cancel5()
	vc3, err := tc.ValidateConfig(ctx5, &pluginv1.ValidateConfigRequest{ConfigJson: []byte(`{"no_such_field":1}`)})
	fmt.Printf("Validate(unknown) → valid=%v msg=%q err=%v\n", vc3.GetValid(), vc3.GetMessage(), err)

	// 非法代理模式
	ctx6, cancel6 := timeoutCtx()
	defer cancel6()
	vc4, err := tc.ValidateConfig(ctx6, &pluginv1.ValidateConfigRequest{ConfigJson: []byte(`{"proxy_mode":"socks4"}`)})
	fmt.Printf("Validate(proxy)   → valid=%v msg=%q err=%v\n", vc4.GetValid(), vc4.GetMessage(), err)
}

func main() {
	probe("原版", "/tmp/s2plugin_extract/runtimes/darwin-arm64/plugin")
	probe("还原版", "/tmp/plugin-reconstructed")
}
