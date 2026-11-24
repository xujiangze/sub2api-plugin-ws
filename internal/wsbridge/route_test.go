package wsbridge_test

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/coder/websocket"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
)

func TestAcquireRouteSeparatesWebSocketProxyCredentials(t *testing.T) {
	proxy, requests := newRouteEchoServer(t)
	cfg := pluginconfig.Default()
	cfg.ProxyMode = "disabled"
	pool := wsbridge.New(cfg, transport.New(cfg))
	var ids []string
	for _, tc := range []struct {
		credentials string
		wantAuth    string
	}{
		{"alice:one", "Basic YWxpY2U6b25l"},
		{"bob:two", "Basic Ym9iOnR3bw=="},
	} {
		route := newRoute(t, strings.Replace(proxy.URL, "://", "://"+tc.credentials+"@", 1), "private-session")
		lease, handshake := acquireRoute(t, pool, "ws://upstream.invalid/responses", cfg, route, "", nil)
		if handshake == nil || lease.ProxyIdentity() != route.Identity() {
			t.Fatal("new WebSocket must report the actual explicit proxy identity")
		}
		request := <-requests
		if request.Get("Proxy-Authorization") != tc.wantAuth {
			t.Fatal("WebSocket dial used the wrong proxy credentials")
		}
		for name, values := range request {
			if strings.Contains(strings.Join(values, " "), "private-session") || strings.Contains(strings.Join(values, " "), route.Key()) {
				t.Fatalf("route metadata leaked into upstream header %q", name)
			}
		}
		ids = append(ids, connectionID(t, lease))
		lease.Release("same-response")
	}
	if ids[0] == ids[1] {
		t.Fatal("credential-distinct routes reused a WebSocket")
	}
}

func TestAcquireRoutePartitionsStickyResponsesBySessionAndRoute(t *testing.T) {
	for _, different := range []string{"session", "credentials"} {
		t.Run(different, func(t *testing.T) {
			proxy, _ := newRouteEchoServer(t)
			cfg := pluginconfig.Default()
			cfg.ProxyMode, cfg.FixedProxyURL = "fixed", "http://127.0.0.1:1"
			pool := wsbridge.New(cfg, transport.New(cfg))
			rawProxy := strings.Replace(proxy.URL, "://", "://alice:one@", 1)
			routeA := newRoute(t, rawProxy, "session-A")
			routeB := newRoute(t, rawProxy, "session-B")
			if different == "credentials" {
				routeB = newRoute(t, strings.Replace(proxy.URL, "://", "://bob:two@", 1), "session-A")
			}
			const rawURL = "ws://upstream.invalid/responses"
			mru, _ := acquireRoute(t, pool, rawURL, cfg, routeA, "", nil)
			sticky, _ := acquireRoute(t, pool, rawURL, cfg, routeA, "", nil)
			stickyID := connectionID(t, sticky)
			sticky.Release("shared-response")
			mru.Release("") // Sticky selection must beat the more recently released connection.

			other, handshake := acquireRoute(t, pool, rawURL, cfg, routeB, "shared-response", nil)
			otherID := connectionID(t, other)
			if handshake == nil || otherID == stickyID || other.ProxyIdentity() != routeB.Identity() {
				t.Fatal("previous_response_id crossed an explicit proxy/session boundary")
			}
			other.Release("shared-response") // The same ID must not erase route A's binding.
			reusedA, handshake := acquireRoute(t, pool, rawURL, cfg, routeA, "shared-response", nil)
			if handshake != nil || connectionID(t, reusedA) != stickyID {
				t.Fatal("another route erased this route's sticky response binding")
			}
			reusedB, handshake := acquireRoute(t, pool, rawURL, cfg, routeB, "shared-response", nil)
			if handshake != nil || connectionID(t, reusedB) != otherID {
				t.Fatal("route-local sticky response was not reusable")
			}
		})
	}
}

func TestAcquireRouteDoesNotReuseDifferentRequestConfig(t *testing.T) {
	server, _ := newRouteEchoServer(t)
	cfg := pluginconfig.Default()
	pool := wsbridge.New(cfg, transport.New(cfg))
	route := newRoute(t, "", "session-A")
	rawURL := "ws" + server.URL[4:]
	first, _ := acquireRoute(t, pool, rawURL, cfg, route, "", nil)
	firstID := connectionID(t, first)
	first.Release("response-A")
	next := cfg
	next.MaxWebSocketMessageBytes = 64
	second, handshake := acquireRoute(t, pool, rawURL, next, route, "response-A", nil)
	if handshake == nil || connectionID(t, second) == firstID {
		t.Fatal("a request-local config change reused a connection with old dial settings")
	}
}

func TestAcquireRouteApplyDuringDialKeepsNonRetiringChanges(t *testing.T) {
	for _, tc := range []struct {
		name   string
		change func(*pluginconfig.Config)
	}{
		{"same config", func(*pluginconfig.Config) {}},
		{"equivalent empty settings", func(c *pluginconfig.Config) {
			c.ExtraHeaders, c.RequestTimezoneProbeURLs = nil, nil
		}},
		{"event read timeout", func(c *pluginconfig.Config) { c.EventReadTimeoutSeconds = 60 }},
		{"dial timeout", func(c *pluginconfig.Config) { c.DialTimeoutSeconds = 5 }},
		{"TLS handshake timeout", func(c *pluginconfig.Config) { c.TLSHandshakeTimeoutSeconds = 5 }},
		{"HTTP cache tuning", func(c *pluginconfig.Config) {
			c.MaxIdleConnections, c.MaxIdleConnectionsPerHost = 20, 10
			c.MaxConnectionsPerHost, c.IdleHTTPConnectionTimeoutSeconds = 30, 45
		}},
		{"idle limits", func(c *pluginconfig.Config) {
			c.MaxIdleWebSocketsPerAccount, c.IdleWebSocketTimeoutSeconds = 3, 60
			c.MaxCachedTransports = 20
		}},
		{"allowlist keeps account", func(c *pluginconfig.Config) {
			c.WebSocketScope, c.WebSocketAccounts = "allowlist", []int64{8}
		}},
		{"denylist excludes another account", func(c *pluginconfig.Config) {
			c.WebSocketScope, c.WebSocketAccounts = "denylist", []int64{9}
		}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			server, _ := newRouteEchoServer(t)
			cfg := pluginconfig.Default()
			tp := transport.New(cfg)
			pool := wsbridge.New(cfg, tp)
			route := newRoute(t, "", "session-A")
			rawURL := "ws" + server.URL[4:]
			decoy, _ := acquireRoute(t, pool, rawURL, cfg, route, "", nil)
			started, proceed := make(chan struct{}), make(chan struct{})
			var unblock sync.Once
			defer unblock.Do(func() { close(proceed) })
			type result struct {
				lease *wsbridge.Lease
				err   error
			}
			results := make(chan result, 1)
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			go func() {
				lease, _, err := pool.AcquireRoute(ctx, rawURL, http.Header{}, 8, 3, "", wsbridge.RequestScope{},
					func(context.Context, http.Header) string {
						close(started)
						<-proceed
						return "Asia/Tokyo"
					}, cfg, route)
				results <- result{lease: lease, err: err}
			}()
			select {
			case <-started:
			case <-ctx.Done():
				t.Fatal("dial did not reach the before-dial barrier")
			}
			next := cfg
			tc.change(&next)
			tp.Apply(next)
			pool.Apply(next)
			unblock.Do(func() { close(proceed) })
			var acquired result
			select {
			case acquired = <-results:
			case <-ctx.Done():
				t.Fatal("dial did not complete after non-retiring Apply")
			}
			if acquired.err != nil {
				t.Fatal(acquired.err)
			}
			t.Cleanup(acquired.lease.MarkBroken)
			id := connectionID(t, acquired.lease)
			acquired.lease.Release("preserved-response")
			decoy.Release("") // A true sticky hit must beat this more recent idle connection.
			reused, handshake := acquireRoute(t, pool, rawURL, next, route, "preserved-response", nil)
			if handshake != nil || connectionID(t, reused) != id || reused.Timezone() != "Asia/Tokyo" {
				t.Fatal("non-retiring Apply lost the in-flight connection or its sticky response binding")
			}
		})
	}
}

func TestAcquireRouteApplyDuringDialDoesNotResurrectGeneration(t *testing.T) {
	for _, tc := range []struct {
		name   string
		revoke func(*pluginconfig.Config)
	}{
		{"disable and re-enable", func(c *pluginconfig.Config) { c.WebSocketEnabled = false }},
		{"exclude and re-allow account", func(c *pluginconfig.Config) {
			c.WebSocketScope, c.WebSocketAccounts = "denylist", []int64{8}
		}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			server, _ := newRouteEchoServer(t)
			cfg := pluginconfig.Default()
			tp := transport.New(cfg)
			pool := wsbridge.New(cfg, tp)
			route := newRoute(t, "", "session-A")
			rawURL := "ws" + server.URL[4:]
			started, proceed := make(chan struct{}), make(chan struct{})
			var unblock sync.Once
			defer unblock.Do(func() { close(proceed) })
			type result struct {
				lease *wsbridge.Lease
				err   error
			}
			results := make(chan result, 1)
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			go func() {
				lease, _, err := pool.AcquireRoute(ctx, rawURL, http.Header{}, 8, 3, "", wsbridge.RequestScope{},
					func(context.Context, http.Header) string {
						close(started)
						<-proceed
						return "Asia/Tokyo"
					}, cfg, route)
				results <- result{lease: lease, err: err}
			}()
			select {
			case <-started:
			case <-ctx.Done():
				t.Fatal("dial did not reach the before-dial hook")
			}
			// Restore the original settings before the dial completes: comparing config
			// values alone cannot detect that this in-flight generation was retired.
			next := cfg
			tc.revoke(&next)
			tp.Apply(next)
			pool.Apply(next)
			tp.Apply(cfg)
			pool.Apply(cfg)
			unblock.Do(func() { close(proceed) })
			var acquired result
			select {
			case acquired = <-results:
			case <-ctx.Done():
				t.Fatal("in-flight dial did not complete after Apply")
			}
			if acquired.err != nil {
				t.Fatal(acquired.err)
			}
			t.Cleanup(acquired.lease.MarkBroken)
			firstID := connectionID(t, acquired.lease)
			if acquired.lease.Timezone() != "Asia/Tokyo" {
				t.Fatal("Apply changed the in-flight lease's pinned timezone")
			}
			acquired.lease.Release("stale-response")
			second, handshake := acquireRoute(t, pool, rawURL, cfg, route, "stale-response", nil)
			if handshake == nil || connectionID(t, second) == firstID {
				t.Fatal("Apply-during-dial resurrected a retired connection generation")
			}
		})
	}
}

func TestAcquireRouteBoundsIdleAcrossSessionPartitions(t *testing.T) {
	for _, limit := range []string{"account", "global", "Apply"} {
		t.Run(limit, func(t *testing.T) {
			server, _ := newRouteEchoServer(t)
			cfg := pluginconfig.Default()
			cfg.MaxIdleWebSocketsPerAccount = 4
			cfg.MaxCachedTransports = 3
			if limit == "account" {
				cfg.MaxIdleWebSocketsPerAccount = 1
			} else if limit == "global" {
				cfg.MaxCachedTransports = 2
			}
			pool := wsbridge.New(cfg, transport.New(cfg))
			rawURL := "ws" + server.URL[4:]
			active, _ := acquireRoute(t, pool, rawURL, cfg, newRoute(t, "", "active"), "", nil)
			activeID := connectionID(t, active)
			var firstID, lastID string
			for i := range 3 {
				accountID := int64(8)
				if limit != "account" {
					accountID += int64(i)
				}
				lease, _ := acquireRouteFor(t, pool, rawURL, accountID, cfg, newRoute(t, "", fmt.Sprintf("session-%d", i)), "", nil)
				lastID = connectionID(t, lease)
				if i == 0 {
					firstID = lastID
				}
				lease.Release("shared-response")
			}
			if limit == "Apply" {
				cfg.MaxCachedTransports = 1
				pool.Apply(cfg)
			}
			lastAccount := int64(8)
			if limit != "account" {
				lastAccount = 10
			}
			recent, handshake := acquireRouteFor(t, pool, rawURL, lastAccount, cfg, newRoute(t, "", "session-2"), "shared-response", nil)
			if handshake != nil || connectionID(t, recent) != lastID {
				t.Fatal("idle limit evicted the most recently released connection")
			}
			oldest, handshake := acquireRoute(t, pool, rawURL, cfg, newRoute(t, "", "session-0"), "shared-response", nil)
			if limit == "account" {
				// Each session has its own bucket: the per-key limit never lets
				// sessions of one account evict each other's sticky connections.
				if handshake != nil || connectionID(t, oldest) != firstID {
					t.Fatal("another session of the same account evicted a sticky connection")
				}
			} else if handshake == nil || connectionID(t, oldest) == firstID {
				t.Fatal("session partitions multiplied the configured idle connection limit")
			}
			if connectionID(t, active) != activeID {
				t.Fatal("idle route pruning interrupted an active stream")
			}
		})
	}
}

func TestAcquireRouteTimezoneUsesSelectedEgressAndPinsOnReuse(t *testing.T) {
	proxy, requests := newRouteEchoServer(t)
	cfg := pluginconfig.Default()
	cfg.ProxyMode, cfg.FixedProxyURL = "fixed", "http://127.0.0.1:1"
	pool := wsbridge.New(cfg, transport.New(cfg))
	var hooks int
	for _, tc := range []struct{ user, timezone string }{
		{"alice", "Asia/Tokyo"}, {"bob", "Europe/London"},
	} {
		route := newRoute(t, strings.Replace(proxy.URL, "://", "://"+tc.user+":secret@", 1), "session-A")
		hook := func(_ context.Context, header http.Header) string {
			hooks++
			if route.ProxyURL().User.Username() != tc.user {
				t.Fatal("timezone hook did not capture the selected egress")
			}
			header.Set("X-Timezone", tc.timezone)
			return tc.timezone
		}
		header := http.Header{"X-Timezone": {"original"}}
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		lease, _, err := pool.AcquireRoute(ctx, "ws://upstream.invalid/responses", header,
			8, 3, "same-response", wsbridge.RequestScope{}, hook, cfg, route)
		cancel()
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(lease.MarkBroken)
		id := connectionID(t, lease)
		request := <-requests
		if request.Get("X-Timezone") != tc.timezone || lease.Timezone() != tc.timezone || lease.ProxyIdentity() != route.Identity() {
			t.Fatal("pinned timezone and actual connection route disagree")
		}
		if header.Get("X-Timezone") != "original" {
			t.Fatal("before-dial hook mutated the caller's headers")
		}
		lease.Release("same-response")
		beforeReuse := hooks
		reused, handshake := acquireRoute(t, pool, "ws://upstream.invalid/responses", cfg, route, "same-response", hook)
		if hooks != beforeReuse || handshake != nil || connectionID(t, reused) != id || reused.Timezone() != tc.timezone {
			t.Fatal("reused route connection reran the hook or lost its pinned timezone")
		}
		reused.Release("same-response")
	}
	if hooks != 2 {
		t.Fatal("each selected egress must be probed only on its new WebSocket dial")
	}
}

func TestAcquireRouteCapturedMessageLimitSurvivesApply(t *testing.T) {
	server, _ := newRouteEchoServer(t)
	cfg := pluginconfig.Default()
	cfg.MaxWebSocketMessageBytes = 64
	tp := transport.New(cfg)
	pool := wsbridge.New(cfg, tp)
	next := cfg
	next.MaxWebSocketMessageBytes = 1 // Too small for even the echo response.
	tp.Apply(next)
	pool.Apply(next)
	route := newRoute(t, "", "session-A")
	rawURL := "ws" + server.URL[4:]
	first, _ := acquireRoute(t, pool, rawURL, cfg, route, "", nil)
	firstID := connectionID(t, first)
	first.Release("old-response")
	second, handshake := acquireRoute(t, pool, rawURL, cfg, route, "old-response", nil)
	if handshake == nil || connectionID(t, second) == firstID {
		t.Fatal("an old request config reentered the current idle/sticky pool")
	}
}

func TestAcquireRouteHTTPFallbackKeepsEgressAndTuningAcrossApply(t *testing.T) {
	started, proceed := make(chan struct{}), make(chan struct{})
	var unblock sync.Once
	proxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if strings.EqualFold(r.Header.Get("Upgrade"), "websocket") {
			close(started)
			<-proceed
			http.Error(w, "force HTTP fallback", http.StatusBadGateway)
			return
		}
		_, _ = io.WriteString(w, r.Header.Get("Proxy-Authorization"))
	}))
	defer proxy.Close()
	defer unblock.Do(func() { close(proceed) })
	var wrongEgress atomic.Int64
	otherProxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		wrongEgress.Add(1)
		_, _ = io.WriteString(w, "wrong egress")
	}))
	defer otherProxy.Close()
	cfg := pluginconfig.Default()
	cfg.MaxIdleConnections = 17
	cfg.EnableHTTP2 = false
	tp := transport.New(cfg)
	pool := wsbridge.New(cfg, tp)
	route := newRoute(t, strings.Replace(proxy.URL, "://", "://alice:one@", 1), "session-A")
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	errors := make(chan error, 1)
	go func() {
		lease, _, err := pool.AcquireRoute(ctx, "ws://upstream.invalid/responses", http.Header{},
			8, 3, "", wsbridge.RequestScope{}, nil, cfg, route)
		if lease != nil {
			lease.MarkBroken()
		}
		errors <- err
	}()
	select {
	case <-started:
	case <-ctx.Done():
		t.Fatal("selected proxy never received WebSocket dial")
	}
	next := pluginconfig.Default()
	next.ProxyMode, next.FixedProxyURL = "fixed", otherProxy.URL
	tp.Apply(next)
	pool.Apply(next)
	unblock.Do(func() { close(proceed) })
	select {
	case err := <-errors:
		if err == nil {
			t.Fatal("test proxy should reject the WebSocket handshake")
		}
	case <-ctx.Done():
		t.Fatal("WebSocket dial did not return for HTTP fallback")
	}
	client, release, _, identity, err := tp.AcquireRoute(8, 3, cfg, route)
	if err != nil {
		t.Fatal(err)
	}
	defer release()
	defer client.CloseIdleConnections()
	tr := client.Transport.(*http.Transport)
	if tr.MaxIdleConns != 17 || tr.ForceAttemptHTTP2 || identity != route.Identity() {
		t.Fatal("Apply changed the fallback request's captured transport settings or proxy identity")
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, "http://upstream.invalid/responses", nil)
	if err != nil {
		t.Fatal(err)
	}
	resp, err := client.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		t.Fatal(err)
	}
	if string(body) != "Basic YWxpY2U6b25l" || wrongEgress.Load() != 0 {
		t.Fatal("WS-to-HTTP fallback drifted to the newly applied proxy")
	}
}

// The local server doubles as an HTTP proxy endpoint and WebSocket upstream.
// Connection IDs travel over real frames so tests never inspect pool internals.
func TestApplyRetiresExplicitRoutesOnlyForTheirOwnSettings(t *testing.T) {
	server, _ := newRouteEchoServer(t)
	cfg := pluginconfig.Default()
	pool := wsbridge.New(cfg, transport.New(cfg))
	rawURL := "ws" + server.URL[4:]
	route := newRoute(t, "", "session")
	explicit, _ := acquireRoute(t, pool, rawURL, cfg, route, "", nil)
	explicitID := connectionID(t, explicit)
	explicit.Release("explicit-response")
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	legacy, _, err := pool.Acquire(ctx, rawURL, http.Header{}, 8, 3, "", "", wsbridge.RequestScope{})
	if err != nil {
		t.Fatal(err)
	}
	legacyID := connectionID(t, legacy)
	legacy.Release("legacy-response")

	next := cfg
	next.ProxyMode = "disabled" // Global egress only; explicit routes carry their own.
	pool.Apply(next)
	kept, handshake := acquireRoute(t, pool, rawURL, next, route, "explicit-response", nil)
	if handshake != nil || connectionID(t, kept) != explicitID {
		t.Fatal("a global proxy mode change retired an explicit-route connection")
	}
	kept.Release("explicit-response")
	redialed, handshake, err := pool.Acquire(ctx, rawURL, http.Header{}, 8, 3, "", "legacy-response", wsbridge.RequestScope{})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(redialed.MarkBroken)
	if handshake == nil || connectionID(t, redialed) == legacyID {
		t.Fatal("a global proxy mode change kept a legacy connection")
	}

	for _, change := range []func(*pluginconfig.Config){
		func(c *pluginconfig.Config) { c.WebSocketEnabled = false },
		func(c *pluginconfig.Config) { c.MaxWebSocketMessageBytes *= 2 },
	} {
		current, _ := acquireRoute(t, pool, rawURL, next, route, "explicit-response", nil)
		currentID := connectionID(t, current)
		current.Release("explicit-response")
		retired := next
		change(&retired)
		pool.Apply(retired)
		pool.Apply(next)
		fresh, handshake := acquireRoute(t, pool, rawURL, next, route, "explicit-response", nil)
		if handshake == nil || connectionID(t, fresh) == currentID {
			t.Fatal("disabling WebSocket or changing route settings kept an explicit-route connection")
		}
		fresh.Release("explicit-response")
	}
}

func TestDialErrorClassifiesEgressFailures(t *testing.T) {
	cfg := pluginconfig.Default()
	cfg.DialTimeoutSeconds = 2
	pool := wsbridge.New(cfg, transport.New(cfg))
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	deadProxy := "http://" + ln.Addr().String()
	_ = ln.Close()
	rejecting := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		http.Error(w, "upstream rejected the upgrade", http.StatusForbidden)
	}))
	t.Cleanup(rejecting.Close)
	for _, tc := range []struct {
		name   string
		proxy  string
		status int
		egress bool
	}{
		{"closed proxy port", deadProxy, 0, true},
		{"upstream rejection", rejecting.URL, http.StatusForbidden, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()
			lease, _, err := pool.AcquireRoute(ctx, "ws://upstream.invalid/responses", http.Header{}, 8, 3, "",
				wsbridge.RequestScope{}, nil, cfg, newRoute(t, tc.proxy, tc.name))
			if lease != nil {
				lease.MarkBroken()
			}
			var dialErr *wsbridge.DialError
			if !errors.As(err, &dialErr) {
				t.Fatalf("dial failure is not a DialError: %v", err)
			}
			if dialErr.StatusCode != tc.status || dialErr.EgressFailure() != tc.egress || dialErr.Error() != dialErr.Unwrap().Error() {
				t.Fatalf("misclassified dial failure: status=%d egress=%t", dialErr.StatusCode, dialErr.EgressFailure())
			}
		})
	}
	proxyAuth := &wsbridge.DialError{Err: errors.New("proxy auth"), StatusCode: http.StatusProxyAuthRequired}
	if !proxyAuth.EgressFailure() {
		t.Fatal("a proxy authentication failure must count as an egress failure")
	}
}

// The local server doubles as an HTTP proxy endpoint and WebSocket upstream.
// Connection IDs travel over real frames so tests never inspect pool internals.
func newRouteEchoServer(t *testing.T) (*httptest.Server, <-chan http.Header) {
	t.Helper()
	requests := make(chan http.Header, 64)
	var nextID atomic.Int64
	var mu sync.Mutex
	var conns []*websocket.Conn
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		requests <- r.Header.Clone()
		id := strconv.FormatInt(nextID.Add(1), 10)
		w.Header().Set("X-Test-Connection", id)
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		mu.Lock()
		conns = append(conns, c)
		mu.Unlock()
		defer c.CloseNow()
		ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()
		for {
			typ, msg, err := c.Read(ctx)
			if err != nil {
				return
			}
			if err := c.Write(ctx, typ, []byte(id+":"+string(msg))); err != nil {
				return
			}
		}
	}))
	t.Cleanup(func() {
		server.Close()
		mu.Lock()
		defer mu.Unlock()
		for _, c := range conns {
			_ = c.CloseNow()
		}
	})
	return server, requests
}

func newRoute(t *testing.T, proxyURL, sessionKey string) transport.Route {
	t.Helper()
	route, err := transport.NewRoute(proxyURL, sessionKey)
	if err != nil {
		t.Fatal(err)
	}
	return route
}

func acquireRoute(t *testing.T, pool *wsbridge.Pool, rawURL string, cfg pluginconfig.Config, route transport.Route, prevID string, hook wsbridge.BeforeDialFunc) (*wsbridge.Lease, http.Header) {
	t.Helper()
	return acquireRouteFor(t, pool, rawURL, 8, cfg, route, prevID, hook)
}

func acquireRouteFor(t *testing.T, pool *wsbridge.Pool, rawURL string, accountID int64, cfg pluginconfig.Config, route transport.Route, prevID string, hook wsbridge.BeforeDialFunc) (*wsbridge.Lease, http.Header) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	lease, handshake, err := pool.AcquireRoute(ctx, rawURL, http.Header{}, accountID, 3, prevID, wsbridge.RequestScope{}, hook, cfg, route)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(lease.MarkBroken)
	return lease, handshake
}

func connectionID(t *testing.T, lease *wsbridge.Lease) string {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	if err := lease.Write(ctx, []byte("probe")); err != nil {
		t.Fatal(err)
	}
	msg, err := lease.Read(ctx)
	if err != nil {
		t.Fatal(err)
	}
	id, suffix, ok := strings.Cut(string(msg), ":")
	if !ok || suffix != "probe" {
		t.Fatal(fmt.Sprintf("unexpected echo %q", msg))
	}
	return id
}
