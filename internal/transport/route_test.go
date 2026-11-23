package transport_test

import (
	"context"
	"crypto/sha256"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
)

func TestAcquireRouteSeparatesProxyCredentials(t *testing.T) {
	proxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.WriteString(w, r.Header.Get("Proxy-Authorization"))
	}))
	defer proxy.Close()
	cfg := pluginconfig.Default()
	pool := transport.New(cfg)
	var clients []*http.Client
	var keys []string
	for _, tc := range []struct {
		credentials string
		wantAuth    string
	}{
		{"alice:one", "Basic YWxpY2U6b25l"},
		{"bob:two", "Basic Ym9iOnR3bw=="},
	} {
		rawProxy := strings.Replace(proxy.URL, "://", "://"+tc.credentials+"@", 1)
		route := mustRoute(t, rawProxy, "private-session")
		client, release, key, identity, err := pool.AcquireRoute(12, 1, cfg, route)
		if err != nil {
			t.Fatal(err)
		}
		defer release()
		defer client.CloseIdleConnections()
		if identity != sha256.Sum256([]byte(rawProxy)) || identity != route.Identity() {
			t.Fatal("proxy identity does not describe the acquired route")
		}
		if key != route.Key() || strings.Contains(key, tc.credentials) || strings.Contains(key, "private-session") {
			t.Fatal("route key must be opaque and stable")
		}
		if got := requestBody(t, client, "http://upstream.invalid/responses"); got != tc.wantAuth {
			t.Fatalf("proxy used incorrect credentials: got %q, want %q", got, tc.wantAuth)
		}
		clients = append(clients, client)
		keys = append(keys, key)
	}
	if clients[0] == clients[1] || keys[0] == keys[1] {
		t.Fatal("different proxy credentials shared an explicit-route transport")
	}
}

func TestRouteIsImmutableAndCredentialSafe(t *testing.T) {
	route := mustRoute(t, "http://alice:secret@127.0.0.1:31337", "private-session")
	identity, session, key := route.Identity(), route.SessionIdentity(), route.Key()
	proxy := route.ProxyURL()
	proxy.Host = "127.0.0.1:1"
	proxy.User = nil
	if got := route.ProxyURL().String(); got != "http://alice:secret@127.0.0.1:31337" {
		t.Fatalf("mutating a URL copy changed the route: %q", got)
	}
	if route.Identity() != identity || route.SessionIdentity() != session || route.Key() != key {
		t.Fatal("mutating a URL copy changed the route identity")
	}
	for _, rendered := range []string{fmt.Sprint(route), fmt.Sprintf("%+v", route), fmt.Sprintf("%#v", route)} {
		for _, secret := range []string{"alice", "secret", "private-session", "127.0.0.1"} {
			if strings.Contains(rendered, secret) {
				t.Fatal("formatted route exposed private route data")
			}
		}
	}
	for _, raw := range []string{"http://alice:secret@%invalid", "ftp://alice:secret@127.0.0.1:21", "missing-scheme"} {
		_, err := transport.NewRoute(raw, "private-session")
		if err == nil || strings.Contains(err.Error(), "secret") || strings.Contains(err.Error(), "private-session") {
			t.Fatal("invalid proxy must return a credential-free validation error")
		}
	}
	direct := mustRoute(t, "", "")
	var zero transport.Route
	if direct.ProxyURL() != nil || direct.Key() != zero.Key() || direct.Identity() != zero.Identity() || direct.SessionIdentity() != zero.SessionIdentity() {
		t.Fatal("the zero route must represent direct egress with an empty session")
	}
}

func TestAcquireRoutePartitionsSessionsAndAccounts(t *testing.T) {
	cfg := pluginconfig.Default()
	pool := transport.New(cfg)
	routeA := mustRoute(t, "http://alice:one@127.0.0.1:31337", "session-A")
	routeB := mustRoute(t, "http://alice:one@127.0.0.1:31337", "session-B")
	acquire := func(accountID int64, route transport.Route) (*http.Client, string, [sha256.Size]byte) {
		t.Helper()
		client, release, key, identity, err := pool.AcquireRoute(accountID, 2, cfg, route)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(release)
		t.Cleanup(client.CloseIdleConnections)
		return client, key, identity
	}
	a, keyA, identityA := acquire(12, routeA)
	aAgain, _, _ := acquire(12, mustRoute(t, "http://alice:one@127.0.0.1:31337", "session-A"))
	b, keyB, identityB := acquire(12, routeB)
	otherAccount, _, _ := acquire(13, routeA)
	if a != aAgain || a == b || a == otherAccount || keyA == keyB {
		t.Fatal("explicit transports must reuse only the same account, proxy and session")
	}
	if identityA != identityB || routeA.SessionIdentity() == routeB.SessionIdentity() {
		t.Fatal("session partitioning must not change actual proxy identity")
	}
	legacy, release, legacyKey, _, err := pool.AcquireWithIdentity(12, 2, routeA.ProxyURL().String())
	if err != nil {
		t.Fatal(err)
	}
	defer release()
	defer legacy.CloseIdleConnections()
	if legacy == a || legacyKey != "http://127.0.0.1:31337" {
		t.Fatal("explicit routes must not alter or share legacy sanitized buckets")
	}
}

func TestAcquireRouteBypassesGlobalProxyMode(t *testing.T) {
	target := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.WriteString(w, "selected route")
	}))
	defer target.Close()
	for _, mode := range []string{"fixed", "disabled"} {
		t.Run(mode, func(t *testing.T) {
			cfg := pluginconfig.Default()
			cfg.ProxyMode, cfg.FixedProxyURL = mode, "http://127.0.0.1:1"
			pool := transport.New(cfg)
			for _, rawProxy := range []string{target.URL, ""} {
				route := mustRoute(t, rawProxy, "selected-session")
				client, release, _, identity, err := pool.AcquireRoute(12, 1, cfg, route)
				if err != nil {
					t.Fatal(err)
				}
				defer release()
				defer client.CloseIdleConnections()
				rawURL := target.URL
				if rawProxy != "" {
					rawURL = "http://upstream.invalid/responses"
				}
				if got := requestBody(t, client, rawURL); got != "selected route" || identity != route.Identity() {
					t.Fatal("global proxy mode overrode the explicit route")
				}
			}
		})
	}
}

func TestAcquireRouteRetainsRequestConfigAcrossApply(t *testing.T) {
	cfg := pluginconfig.Default()
	cfg.MaxIdleConnections = 17
	cfg.MaxIdleConnectionsPerHost = 7
	cfg.MaxConnectionsPerHost = 9
	cfg.IdleHTTPConnectionTimeoutSeconds = 19
	cfg.TLSHandshakeTimeoutSeconds = 6
	cfg.EnableHTTP2 = false
	pool := transport.New(cfg)
	route := mustRoute(t, "", "session-A")
	acquire := func(snapshot pluginconfig.Config) *http.Client {
		t.Helper()
		client, release, _, _, err := pool.AcquireRoute(12, 3, snapshot, route)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(release)
		t.Cleanup(client.CloseIdleConnections)
		return client
	}
	before := acquire(cfg)
	next := pluginconfig.Default()
	next.ProxyMode, next.FixedProxyURL = "fixed", "http://127.0.0.1:1"
	pool.Apply(next)
	fallback := acquire(cfg)
	for _, client := range []*http.Client{before, fallback} {
		tr := client.Transport.(*http.Transport)
		if tr.MaxIdleConns != 17 || tr.MaxIdleConnsPerHost != 7 || tr.MaxConnsPerHost != 12 || tr.ForceAttemptHTTP2 ||
			tr.IdleConnTimeout != 19*time.Second || tr.TLSHandshakeTimeout != 6*time.Second || tr.Proxy != nil {
			t.Fatal("Apply changed the request-local transport tuning or explicit direct egress")
		}
	}
	latest := acquire(next)
	if latest == fallback {
		t.Fatal("different request-local transport settings shared a client")
	}
}

func TestAcquireRouteUsesGlobalCacheCapacityForOldRequestSnapshots(t *testing.T) {
	requestConfig := pluginconfig.Default()
	pool := transport.New(requestConfig)
	next := requestConfig
	next.MaxCachedTransports = 1
	pool.Apply(next)
	first, release, _, _, err := pool.AcquireRoute(12, 1, requestConfig, mustRoute(t, "", "session-A"))
	if err != nil {
		t.Fatal(err)
	}
	defer release()
	defer first.CloseIdleConnections()
	second, releaseSecond, _, _, err := pool.AcquireRoute(12, 1, requestConfig, mustRoute(t, "", "session-B"))
	if err == nil {
		defer releaseSecond()
		defer second.CloseIdleConnections()
		t.Fatal("an old request config bypassed the global transport cache capacity")
	}
	release()
	second, releaseSecond, _, _, err = pool.AcquireRoute(12, 1, requestConfig, mustRoute(t, "", "session-B"))
	if err != nil {
		t.Fatalf("idle route could not be evicted: %v", err)
	}
	defer releaseSecond()
	defer second.CloseIdleConnections()
	if first == second {
		t.Fatal("a new session reused the evicted session's transport")
	}
}

func mustRoute(t *testing.T, proxyURL, sessionKey string) transport.Route {
	t.Helper()
	route, err := transport.NewRoute(proxyURL, sessionKey)
	if err != nil {
		t.Fatal(err)
	}
	return route
}

func requestBody(t *testing.T, client *http.Client, rawURL string) string {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, rawURL, nil)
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
	return string(body)
}
