package pluginserver

import (
	"errors"
	"strings"
	"testing"
	"unicode/utf8"

	"google.golang.org/protobuf/proto"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

// proto3 string 字段拒绝非法 UTF-8：截断切开多字节字符时错误帧会 Marshal
// 失败、被静默丢弃，宿主只能看到没有原因的断流。
func TestPublicErrorKeepsValidUTF8(t *testing.T) {
	long := errors.New(strings.Repeat("断", 200)) // 600 字节，第 512 字节落在字符中间
	frame := func(msg string) *pluginv1.ForwardResponse {
		return &pluginv1.ForwardResponse{Frame: &pluginv1.ForwardResponse_Error{
			Error: &pluginv1.ForwardResponseError{Code: "PLUGIN_WS_STREAM", Message: msg},
		}}
	}
	if _, err := proto.Marshal(frame(long.Error()[:512])); err == nil {
		t.Fatal("前提不成立：残缺 UTF-8 本应让错误帧 Marshal 失败")
	}
	msg := publicError(long)
	if len(msg) > 512 || !utf8.ValidString(msg) {
		t.Fatalf("publicError 结果须 ≤512 字节且为合法 UTF-8，得到 %d 字节 valid=%v", len(msg), utf8.ValidString(msg))
	}
	if _, err := proto.Marshal(frame(msg)); err != nil {
		t.Fatalf("清洗后的错误帧应可 Marshal: %v", err)
	}
}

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
	denyCfg := pluginconfig.Default()
	denyCfg.WebSocketScope = "denylist"
	denyCfg.WebSocketAccounts = []int64{42}
	emptyDeny := pluginconfig.Default()
	emptyDeny.WebSocketScope = "denylist"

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
		{"denylist 命中", denyCfg, 42, false},
		{"denylist 未命中", denyCfg, 7, true},
		{"denylist 空名单", emptyDeny, 42, true},
		{"总开关关闭仍优先", disabledWithScope(allowCfg), 42, false},
		{"总开关关闭对 denylist 同样优先", disabledWithScope(denyCfg), 7, false},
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
