package wsbridge

import (
	"context"
	"maps"
	"net/http"
	"net/http/httptest"
	"slices"
	"testing"
	"time"

	"github.com/coder/websocket"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
)

func newEchoPool(t *testing.T) (*Pool, string) {
	t.Helper()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		defer c.CloseNow()
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		for {
			typ, msg, err := c.Read(ctx)
			if err != nil {
				return
			}
			if err := c.Write(ctx, typ, msg); err != nil {
				return
			}
		}
	}))
	cfg := pluginconfig.Default()
	cfg.IdleWebSocketTimeoutSeconds = 90
	p := New(cfg, transport.New(cfg))
	t.Cleanup(server.Close)
	t.Cleanup(func() { closeAll(p) })
	return p, "ws" + server.URL[4:]
}

// closeAll 关闭池里仍登记的全部连接（Apply 不再无条件关闭连接）。
func closeAll(p *Pool) {
	p.mu.Lock()
	conns := slices.Collect(maps.Keys(p.all))
	p.mu.Unlock()
	for _, c := range conns {
		c.ws.CloseNow()
	}
}

func acquireEcho(t *testing.T, p *Pool, rawURL string) *Lease {
	t.Helper()
	return acquireEchoFor(t, p, rawURL, 8)
}

func acquireEchoFor(t *testing.T, p *Pool, rawURL string, accountID int64) *Lease {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	lease, _, err := p.Acquire(ctx, rawURL, http.Header{}, accountID, 3, "", "", RequestScope{})
	if err != nil {
		t.Fatal(err)
	}
	return lease
}

func requireEcho(t *testing.T, lease *Lease) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	if err := lease.Write(ctx, []byte("still-active")); err != nil {
		t.Fatalf("active connection write failed: %v", err)
	}
	msg, err := lease.Read(ctx)
	if err != nil || string(msg) != "still-active" {
		t.Fatalf("active connection read: %q, %v", msg, err)
	}
}

// requireClosed 等待连接被后台关闭（退役连接的关闭是异步的）。
func requireClosed(t *testing.T, c *conn) {
	t.Helper()
	deadline := time.Now().Add(3 * time.Second)
	for {
		ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
		err := c.ws.Write(ctx, websocket.MessageText, []byte("probe"))
		cancel()
		if err != nil {
			return
		}
		if time.Now().After(deadline) {
			t.Fatal("retired connection was not closed")
		}
		time.Sleep(10 * time.Millisecond)
	}
}

func TestIdleTimeoutDoesNotCloseActiveConnection(t *testing.T) {
	p, rawURL := newEchoPool(t)
	active := acquireEcho(t, p, rawURL)
	p.mu.Lock()
	active.c.idleSince = time.Now().Add(-10 * time.Minute)
	p.mu.Unlock()
	other := acquireEcho(t, p, rawURL)
	defer other.MarkBroken()
	if active.c == other.c {
		t.Fatal("active connection must not be reused")
	}
	requireEcho(t, active)
	beforeRelease := time.Now()
	active.Release("resp-long")
	p.mu.Lock()
	if active.c.inUse || active.c.idleSince.Before(beforeRelease) {
		t.Error("idle timeout must start when the active request returns its connection")
	}
	p.cleanupExpiredLocked(time.Now())
	removed := active.c.removed
	p.mu.Unlock()
	if removed {
		t.Fatal("just-released long request was treated as expired")
	}
	reused := acquireEcho(t, p, rawURL)
	defer reused.MarkBroken()
	if reused.c != active.c {
		t.Fatal("long request's connection should remain reusable after release")
	}
	requireEcho(t, reused)
}

func TestIdleTimeoutExpiresOnlyReturnedConnection(t *testing.T) {
	p, rawURL := newEchoPool(t)
	lease := acquireEcho(t, p, rawURL)
	lease.Release("resp-old")
	p.mu.Lock()
	lease.c.idleSince = time.Now().Add(-91 * time.Second)
	p.mu.Unlock()
	next := acquireEcho(t, p, rawURL)
	defer next.MarkBroken()
	p.mu.Lock()
	removed := lease.c.removed
	_, sticky := p.sticky[stickyKey(8, "resp-old")]
	p.mu.Unlock()
	if !removed || sticky || next.c == lease.c {
		t.Fatal("idle expiry must remove the returned connection and its response bindings")
	}
	requireEcho(t, next)
}

func TestIdlePruningDoesNotCloseActiveConnection(t *testing.T) {
	p, rawURL := newEchoPool(t)
	p.cfg.MaxIdleWebSocketsPerAccount = 1
	active := acquireEcho(t, p, rawURL)
	defer active.MarkBroken()
	first := acquireEcho(t, p, rawURL)
	second := acquireEcho(t, p, rawURL)
	first.Release("first")
	second.Release("second")
	p.mu.Lock()
	activeRemoved, firstRemoved := active.c.removed, first.c.removed
	idleCount := len(p.idle[active.c.key])
	p.mu.Unlock()
	if activeRemoved || !firstRemoved || idleCount != 1 {
		t.Fatalf("pruning touched the wrong connections: activeRemoved=%v firstRemoved=%v idleCount=%d", activeRemoved, firstRemoved, idleCount)
	}
	requireEcho(t, active)
}

// 宿主保存与测试配置都会 Apply。拨号设置不变时，在用与空闲连接、粘性绑定
// 都应原样保留。
func TestApplyKeepsConnectionsWhenDialSettingsUnchanged(t *testing.T) {
	for _, tc := range []struct {
		name   string
		change func(*pluginconfig.Config)
	}{
		{"same config", func(*pluginconfig.Config) {}},
		{"event read timeout", func(c *pluginconfig.Config) { c.EventReadTimeoutSeconds = 60 }},
		{"dial timeout", func(c *pluginconfig.Config) { c.DialTimeoutSeconds = 5 }},
		{"allowlist keeps account", func(c *pluginconfig.Config) {
			c.WebSocketScope, c.WebSocketAccounts = "allowlist", []int64{8}
		}},
		{"denylist excludes another account", func(c *pluginconfig.Config) {
			c.WebSocketScope, c.WebSocketAccounts = "denylist", []int64{9}
		}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			p, rawURL := newEchoPool(t)
			active := acquireEcho(t, p, rawURL)
			defer active.MarkBroken()
			idle := acquireEcho(t, p, rawURL)
			idle.Release("resp-idle")

			cfg := p.config()
			tc.change(&cfg)
			p.Apply(cfg)

			p.mu.Lock()
			retired := active.c.removed || idle.c.removed
			bound := p.sticky[stickyKey(8, "resp-idle")] == idle.c
			p.mu.Unlock()
			if retired || !bound {
				t.Fatalf("Apply retired connections: retired=%v stickyBound=%v", retired, bound)
			}
			requireEcho(t, active)

			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			reused, _, err := p.Acquire(ctx, rawURL, http.Header{}, 8, 3, "", "resp-idle", RequestScope{})
			if err != nil {
				t.Fatal(err)
			}
			defer reused.MarkBroken()
			if reused.c != idle.c {
				t.Fatal("previous_response_id must still route to the connection kept by Apply")
			}
			requireEcho(t, reused)
		})
	}
}

// 拨号设置变化或关闭 WS 时全部连接退役：空闲连接立即关闭；在用连接跑完
// 当前响应，归还时关闭，不回池。
func TestApplyRetiresConnectionsWhenDialSettingsChange(t *testing.T) {
	for _, tc := range []struct {
		name   string
		change func(*pluginconfig.Config)
	}{
		{"proxy mode", func(c *pluginconfig.Config) { c.ProxyMode = "disabled" }},
		{"extra headers", func(c *pluginconfig.Config) { c.ExtraHeaders = map[string]string{"X-Test": "1"} }},
		{"message limit", func(c *pluginconfig.Config) { c.MaxWebSocketMessageBytes *= 2 }},
			{"tcp keepalive", func(c *pluginconfig.Config) { c.TCPKeepAliveSeconds++ }},
			{"websocket disabled", func(c *pluginconfig.Config) { c.WebSocketEnabled = false }},
			{"timezone mode", func(c *pluginconfig.Config) { c.RequestTimezoneMode = "off" }},
			{"fixed timezone", func(c *pluginconfig.Config) {
				c.RequestTimezoneMode = "fixed"
				c.FixedRequestTimezone = "Asia/Singapore"
			}},
			{"timezone probe urls", func(c *pluginconfig.Config) {
				c.RequestTimezoneProbeURLs = []string{"https://ipwho.is/"}
			}},
		} {
		t.Run(tc.name, func(t *testing.T) {
			p, rawURL := newEchoPool(t)
			active := acquireEcho(t, p, rawURL)
			idle := acquireEcho(t, p, rawURL)
			idle.Release("resp-idle")

			cfg := p.config()
			tc.change(&cfg)
			p.Apply(cfg)

			p.mu.Lock()
			retired := active.c.removed && idle.c.removed
			_, bound := p.sticky[stickyKey(8, "resp-idle")]
			p.mu.Unlock()
			if !retired || bound {
				t.Fatalf("Apply kept connections: retired=%v stickyBound=%v", retired, bound)
			}
			requireClosed(t, idle.c)
			requireEcho(t, active)

			active.Release("resp-active")
			requireClosed(t, active.c)
			p.mu.Lock()
			pooled := len(p.all) + len(p.idle) + len(p.sticky)
			p.mu.Unlock()
			if pooled != 0 {
				t.Fatalf("retired connection returned to the pool: %d entries", pooled)
			}
		})
	}
}

// 名单变化只退役不再允许 WS 的账号（9）的连接，账号 8 的连接保留。
func TestApplyRetiresOnlyAccountsLosingWebSocket(t *testing.T) {
	for _, tc := range []struct {
		scope    string
		accounts []int64
	}{
		{"allowlist", []int64{8}},
		{"denylist", []int64{9}},
	} {
		t.Run(tc.scope, func(t *testing.T) {
			p, rawURL := newEchoPool(t)
			kept := acquireEchoFor(t, p, rawURL, 8)
			dropped := acquireEchoFor(t, p, rawURL, 9)
			active := acquireEchoFor(t, p, rawURL, 9)
			kept.Release("")
			dropped.Release("")

			cfg := p.config()
			cfg.WebSocketScope, cfg.WebSocketAccounts = tc.scope, tc.accounts
			p.Apply(cfg)

			p.mu.Lock()
			keptRemoved, droppedRemoved, activeRemoved := kept.c.removed, dropped.c.removed, active.c.removed
			p.mu.Unlock()
			if keptRemoved || !droppedRemoved || !activeRemoved {
				t.Fatalf("retired wrong accounts: kept=%v dropped=%v active=%v", keptRemoved, droppedRemoved, activeRemoved)
			}
			requireClosed(t, dropped.c)
			requireEcho(t, active)
			active.Release("")
			requireClosed(t, active.c)

			reused := acquireEchoFor(t, p, rawURL, 8)
			defer reused.MarkBroken()
			if reused.c != kept.c {
				t.Fatal("account still allowed WS lost its idle connection")
			}
		})
	}
}

func TestApplyEnforcesNewIdleLimits(t *testing.T) {
	t.Run("max idle per bucket", func(t *testing.T) {
		p, rawURL := newEchoPool(t)
		older := acquireEcho(t, p, rawURL)
		newer := acquireEcho(t, p, rawURL)
		older.Release("")
		newer.Release("")
		p.mu.Lock()
		older.c.idleSince = time.Now().Add(-time.Minute)
		p.mu.Unlock()

		cfg := p.config()
		cfg.MaxIdleWebSocketsPerAccount = 1
		p.Apply(cfg)

		p.mu.Lock()
		olderRemoved, newerRemoved := older.c.removed, newer.c.removed
		p.mu.Unlock()
		if !olderRemoved || newerRemoved {
			t.Fatalf("Apply must prune to the new limit, oldest first: older=%v newer=%v", olderRemoved, newerRemoved)
		}
		requireClosed(t, older.c)
	})
	t.Run("idle timeout", func(t *testing.T) {
		p, rawURL := newEchoPool(t)
		stale := acquireEcho(t, p, rawURL)
		stale.Release("")
		p.mu.Lock()
		stale.c.idleSince = time.Now().Add(-time.Minute)
		p.mu.Unlock()

		cfg := p.config()
		cfg.IdleWebSocketTimeoutSeconds = 30
		p.Apply(cfg)

		p.mu.Lock()
		removed := stale.c.removed
		p.mu.Unlock()
		if !removed {
			t.Fatal("Apply must expire idle connections under the new timeout")
		}
		requireClosed(t, stale.c)
	})
}

// 上游不回应关闭帧时，关闭握手要等满 5 秒超时；Apply 与归还都不能等它。
func TestApplyAndReleaseDoNotWaitForCloseHandshake(t *testing.T) {
	hold := make(chan struct{})
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		defer c.CloseNow()
		<-hold
	}))
	t.Cleanup(server.Close)
	t.Cleanup(func() { close(hold) })
	cfg := pluginconfig.Default()
	p := New(cfg, transport.New(cfg))
	rawURL := "ws" + server.URL[4:]

	idle := acquireEcho(t, p, rawURL)
	active := acquireEcho(t, p, rawURL)
	idle.Release("")
	cfg.ExtraHeaders = map[string]string{"X-Test": "1"}
	started := time.Now()
	p.Apply(cfg)
	if elapsed := time.Since(started); elapsed > time.Second {
		t.Fatalf("Apply waited %s for a close handshake", elapsed)
	}
	started = time.Now()
	active.Release("")
		if elapsed := time.Since(started); elapsed > time.Second {
			t.Fatalf("releasing a retired connection waited %s for a close handshake", elapsed)
		}
	}

	func TestAcquireWithBeforeDialPinsTimezoneOnlyOnNewDial(t *testing.T) {
		var seenHeaders []string
		server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			seenHeaders = append(seenHeaders, r.Header.Get("X-Timezone"))
			c, err := websocket.Accept(w, r, nil)
			if err != nil {
				return
			}
			defer c.CloseNow()
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			for {
				typ, msg, err := c.Read(ctx)
				if err != nil {
					return
				}
				if err := c.Write(ctx, typ, msg); err != nil {
					return
				}
			}
		}))
		t.Cleanup(server.Close)

		cfg := pluginconfig.Default()
		p := New(cfg, transport.New(cfg))
		t.Cleanup(func() { closeAll(p) })
		rawURL := "ws" + server.URL[4:]

		dialHooks := 0
		origHdr := http.Header{"X-Timezone": {"Asia/Shanghai"}}
		lease1, _, err := p.AcquireWithBeforeDial(context.Background(), rawURL, origHdr, 8, 2, "", "", RequestScope{}, func(_ context.Context, hdr http.Header) string {
			dialHooks++
			hdr.Set("X-Timezone", "America/Los_Angeles")
			return "America/Los_Angeles"
		})
		if err != nil {
			t.Fatal(err)
		}
		if origHdr.Get("X-Timezone") != "Asia/Shanghai" {
			t.Fatal("beforeDial 不应修改调用方原始 header")
		}
		if dialHooks != 1 || len(seenHeaders) != 1 || seenHeaders[0] != "America/Los_Angeles" {
			t.Fatalf("握手前钩子未生效: hooks=%d headers=%v", dialHooks, seenHeaders)
		}
		if got := lease1.Timezone(); got != "America/Los_Angeles" {
			t.Fatalf("钉定时区=%q，期望 America/Los_Angeles", got)
		}
		// 已钉定的时区不可被二次覆盖。
		if got := lease1.PinTimezone("Asia/Tokyo"); got != "America/Los_Angeles" {
			t.Fatalf("已钉定时区被覆盖为 %q", got)
		}
		lease1.Release("resp-tz-1")

		// 粘性复用同一连接：不得再次触发 beforeDial，沿用已钉定时区。
		lease2, _, err := p.AcquireWithBeforeDial(context.Background(), rawURL, origHdr, 8, 2, "", "resp-tz-1", RequestScope{}, func(_ context.Context, hdr http.Header) string {
			dialHooks++
			return "Europe/London"
		})
		if err != nil {
			t.Fatal(err)
		}
		defer lease2.MarkBroken()
		if dialHooks != 1 || lease2.c != lease1.c || lease2.Timezone() != "America/Los_Angeles" {
			t.Fatalf("复用连接应跳过 beforeDial 并保留钉定时区: hooks=%d tz=%q", dialHooks, lease2.Timezone())
		}

		// 若建连时未钉定（空串），发帧补探后允许钉定一次。
		lease3, _, err := p.AcquireWithBeforeDial(context.Background(), rawURL, http.Header{}, 9, 2, "", "", RequestScope{}, func(_ context.Context, hdr http.Header) string {
			return ""
		})
		if err != nil {
			t.Fatal(err)
		}
		defer lease3.MarkBroken()
		if lease3.Timezone() != "" {
			t.Fatalf("空钉定期望空串，得到 %q", lease3.Timezone())
		}
		if got := lease3.PinTimezone("Asia/Tokyo"); got != "Asia/Tokyo" {
			t.Fatalf("惰性钉定失败，得到 %q", got)
		}
	}
