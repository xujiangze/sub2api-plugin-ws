package main

import (
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver"
	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

func main() {
	pluginv1.Serve(pluginserver.New())
}
