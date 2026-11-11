package pluginconfig

import (
	"strings"
	"testing"
)

func TestDefaultsMatchOriginalBinary(t *testing.T) {
	// 回归锚点：e2e 对照原版二进制的 normalized 输出（见 test/e2e）。
	cfg := Default()
	if cfg.MaxWebSocketMessageBytes != 16<<20 {
		t.Errorf("max_websocket_message_bytes 默认应为 16 MiB，得到 %d", cfg.MaxWebSocketMessageBytes)
	}
	if cfg.MaxRequestBodyBytes != 256<<20 {
		t.Errorf("max_request_body_bytes 默认应为 256 MiB，得到 %d", cfg.MaxRequestBodyBytes)
	}
}

// v0.3.8 起默认值取多任务交错续聊场景的建议值。
func TestDefaultsForMultiTaskWorkloads(t *testing.T) {
	cfg := Default()
	for _, c := range []struct {
		name      string
		got, want any
	}{
		{"websocket_enabled", cfg.WebSocketEnabled, true},
		{"http_fallback_before_first_event", cfg.HTTPFallbackBeforeFirstEvent, true},
		{"websocket_scope", cfg.WebSocketScope, "all"},
		{"dial_timeout_seconds", cfg.DialTimeoutSeconds, 30},
		{"first_event_timeout_seconds", cfg.FirstEventTimeoutSeconds, 30},
		{"event_read_timeout_seconds", cfg.EventReadTimeoutSeconds, 900},
		{"idle_websocket_timeout_seconds", cfg.IdleWebSocketTimeoutSeconds, 900},
		{"max_idle_websockets_per_account", cfg.MaxIdleWebSocketsPerAccount, 4},
		{"max_websocket_message_bytes", cfg.MaxWebSocketMessageBytes, int64(16777216)},
	} {
		if c.got != c.want {
			t.Errorf("%s 默认应为 %v，得到 %v", c.name, c.want, c.got)
		}
	}
}

func TestParseWebSocketScopeDefaults(t *testing.T) {
	cfg, _, err := Parse(nil)
	if err != nil {
		t.Fatalf("空配置应返回默认值: %v", err)
	}
	if cfg.WebSocketScope != "all" {
		t.Fatalf("默认 scope 应为 all，得到 %q", cfg.WebSocketScope)
	}
	if len(cfg.WebSocketAccounts) != 0 {
		t.Fatalf("默认名单应为空，得到 %v", cfg.WebSocketAccounts)
	}
	if !cfg.WSAccountAllowed(42) {
		t.Fatal("all 模式下任意账号都应允许 WS")
	}
}

func TestParseAllowlist(t *testing.T) {
	cfg, _, err := Parse([]byte(`{"websocket_scope":"allowlist","websocket_accounts":[1,42]}`))
	if err != nil {
		t.Fatalf("合法 allowlist 配置被拒: %v", err)
	}
	if !cfg.WSAccountAllowed(1) || !cfg.WSAccountAllowed(42) {
		t.Fatal("名单内账号应允许 WS")
	}
	if cfg.WSAccountAllowed(7) {
		t.Fatal("名单外账号不应允许 WS")
	}
}

func TestParseAllowlistEmptyIsFailClosed(t *testing.T) {
	cfg, _, err := Parse([]byte(`{"websocket_scope":"allowlist"}`))
	if err != nil {
		t.Fatalf("allowlist+空名单应合法: %v", err)
	}
	if cfg.WSAccountAllowed(1) {
		t.Fatal("allowlist 空名单应无人允许 WS（fail-closed）")
	}
}

func TestParseDenylist(t *testing.T) {
	cfg, _, err := Parse([]byte(`{"websocket_scope":"Denylist","websocket_accounts":[1,42]}`))
	if err != nil {
		t.Fatalf("合法 denylist 配置被拒: %v", err)
	}
	if cfg.WebSocketScope != "denylist" {
		t.Fatalf("scope 应规范化为 denylist，得到 %q", cfg.WebSocketScope)
	}
	if cfg.WSAccountAllowed(1) || cfg.WSAccountAllowed(42) {
		t.Fatal("排除名单内账号不应允许 WS")
	}
	if !cfg.WSAccountAllowed(7) {
		t.Fatal("排除名单外账号应允许 WS")
	}
}

func TestParseDenylistEmptyAllowsAll(t *testing.T) {
	cfg, _, err := Parse([]byte(`{"websocket_scope":"denylist","websocket_accounts":[]}`))
	if err != nil {
		t.Fatalf("denylist+空名单应合法: %v", err)
	}
	if !cfg.WSAccountAllowed(1) {
		t.Fatal("denylist 空名单应等同 all")
	}
}

func TestParseScopeRejectsAllWithAccounts(t *testing.T) {
	_, _, err := Parse([]byte(`{"websocket_scope":"all","websocket_accounts":[1]}`))
	if err == nil || !strings.Contains(err.Error(), "websocket_scope=all") {
		t.Fatalf("all 模式带名单应报错，得到 %v", err)
	}
}

func TestParseScopeInvalid(t *testing.T) {
	if _, _, err := Parse([]byte(`{"websocket_scope":"some"}`)); err == nil {
		t.Fatal("非法 scope 应报错")
	}
}

func TestParseAccountsInvalid(t *testing.T) {
	cases := []struct {
		name string
		json string
		want string
	}{
		{"非正整数", `{"websocket_scope":"allowlist","websocket_accounts":[0]}`, "正整数"},
		{"负数", `{"websocket_scope":"allowlist","websocket_accounts":[-3]}`, "正整数"},
		{"重复", `{"websocket_scope":"allowlist","websocket_accounts":[5,5]}`, "重复"},
		{"排除名单非正整数", `{"websocket_scope":"denylist","websocket_accounts":[0]}`, "正整数"},
		{"排除名单重复", `{"websocket_scope":"denylist","websocket_accounts":[5,5]}`, "重复"},
	}
	for _, c := range cases {
		_, _, err := Parse([]byte(c.json))
		if err == nil || !strings.Contains(err.Error(), c.want) {
			t.Errorf("%s: 应报 %q，得到 %v", c.name, c.want, err)
		}
	}
}

func TestParseAccountsOverLimit(t *testing.T) {
	var b strings.Builder
	b.WriteString(`{"websocket_scope":"allowlist","websocket_accounts":[`)
	for i := 0; i < 1025; i++ {
		if i > 0 {
			b.WriteByte(',')
		}
		b.WriteString("1000")
	}
	b.WriteString("]}")
	if _, _, err := Parse([]byte(b.String())); err == nil || !strings.Contains(err.Error(), "1024") {
		t.Fatalf("超过 1024 个账号应报错，得到 %v", err)
	}
}
