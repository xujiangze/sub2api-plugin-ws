package pluginserver

import (
	"testing"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

func wsStart(accountID int64) *pluginv1.ForwardRequestStart {
	return &pluginv1.ForwardRequestStart{
		Platform:  "openai",
		AccountId: accountID,
		Method:    "POST",
		Url:       "https://api.openai.com/v1/responses",
	}
}

func TestEligibleForWebSocketAccountGating(t *testing.T) {
	streamBody := []byte(`{"model":"gpt-5","stream":true}`)
	allowCfg := pluginconfig.Default()
	allowCfg.WebSocketScope = "allowlist"
	allowCfg.WebSocketAccounts = []int64{42}
	emptyAllow := pluginconfig.Default()
	emptyAllow.WebSocketScope = "allowlist"

	cases := []struct {
		name string
		cfg  pluginconfig.Config
		acct int64
		want bool
	}{
		{"all 模式任意账号", pluginconfig.Default(), 7, true},
		{"allowlist 命中", allowCfg, 42, true},
		{"allowlist 未命中", allowCfg, 7, false},
		{"allowlist 空名单", emptyAllow, 42, false},
		{"总开关关闭仍优先", disabledWithScope(allowCfg), 42, false},
	}
	for _, c := range cases {
		if got := eligibleForWebSocket(wsStart(c.acct), streamBody, c.cfg); got != c.want {
			t.Errorf("%s: 期望 %v，得到 %v", c.name, c.want, got)
		}
	}
}

func disabledWithScope(cfg pluginconfig.Config) pluginconfig.Config {
	cfg.WebSocketEnabled = false
	return cfg
}
