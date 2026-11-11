package wsbridge

import (
	"context"
	"net/http"
	"net/http/httptest"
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
	t.Cleanup(func() { p.Apply(cfg) })
	return p, "ws" + server.URL[4:]
}

func acquireEcho(t *testing.T, p *Pool, rawURL string) *Lease {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	lease, _, err := p.Acquire(ctx, rawURL, http.Header{}, 8, 3, "", "", RequestScope{})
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

func TestApplyClosesActiveConnection(t *testing.T) {
	p, rawURL := newEchoPool(t)
	active := acquireEcho(t, p, rawURL)
	p.Apply(p.config())
	p.mu.Lock()
	removed := active.c.removed
	p.mu.Unlock()
	if !removed {
		t.Fatal("Apply must remove old pool connections")
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	if err := active.Write(ctx, []byte("after-apply")); err == nil {
		t.Fatal("Apply currently drains active WebSockets as well")
	}
}
