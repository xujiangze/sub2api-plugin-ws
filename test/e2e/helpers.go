package main

import (
	"context"
	"os/exec"
	"time"

	hcplugin "github.com/hashicorp/go-plugin"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

func cmdOf(bin string) *exec.Cmd { return exec.Command(bin) }

func timeoutCtx() (context.Context, context.CancelFunc) {
	return context.WithTimeout(context.Background(), 8*time.Second)
}

func dispense(client *hcplugin.Client) (any, error) {
	proto, err := client.Client()
	if err != nil {
		return nil, err
	}
	return proto.Dispense(pluginv1.TransportPluginName)
}
