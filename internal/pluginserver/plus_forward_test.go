package pluginserver

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

// Observe the selected proxy on the wire; these proxies also act as the
// upstream, so no test needs an external account, DNS, or network service.
type plusWireProxy struct {
	srv          *httptest.Server
	mu           sync.Mutex
	sessions     []string
	transports   []string
	blockSession string
	entered      chan struct{}
	unblock      chan struct{}
	once         sync.Once
	rejectWS     bool
	status       int  // answer HTTP requests with this status instead of 200
	disconnect   bool // drop HTTP connections after reading the whole request
}

func newPlusWireProxy(t *testing.T, block string, rejectWS bool) *plusWireProxy {
	t.Helper()
	return startPlusWireProxy(t, &plusWireProxy{blockSession: block, rejectWS: rejectWS})
}

func startPlusWireProxy(t *testing.T, p *plusWireProxy) *plusWireProxy {
	t.Helper()
	p.entered, p.unblock = make(chan struct{}), make(chan struct{})
	p.srv = httptest.NewServer(http.HandlerFunc(p.serve))
	t.Cleanup(func() { p.once.Do(func() { close(p.unblock) }); p.srv.Close() })
	return p
}

// newPlusClosingProxy accepts TCP connections and closes them at once, so a
// CONNECT tunnel fails before any request bytes are written.
func newPlusClosingProxy(t *testing.T) (string, *atomic.Int32) {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = ln.Close() })
	var accepted atomic.Int32
	go func() {
		for {
			conn, err := ln.Accept()
			if err != nil {
				return
			}
			accepted.Add(1)
			_ = conn.Close()
		}
	}()
	return "http://" + ln.Addr().String(), &accepted
}

func (p *plusWireProxy) serve(w http.ResponseWriter, r *http.Request) {
	isWS := strings.EqualFold(r.Header.Get("Upgrade"), "websocket")
	transport := "http"
	if isWS {
		transport = "websocket"
	}
	session := r.Header.Get("Session_id")
	p.mu.Lock()
	p.sessions = append(p.sessions, session)
	p.transports = append(p.transports, transport)
	n := len(p.sessions)
	p.mu.Unlock()
	if isWS && p.rejectWS {
		http.Error(w, "test preflight rejection", http.StatusServiceUnavailable)
		return
	}
	if !isWS && p.disconnect {
		_, _ = io.Copy(io.Discard, r.Body)
		if conn, _, err := w.(http.Hijacker).Hijack(); err == nil {
			_ = conn.Close()
		}
		return
	}
	if n == 1 && session == p.blockSession && p.blockSession != "" {
		close(p.entered)
		select {
		case <-p.unblock:
		case <-r.Context().Done():
			return
		}
	}
	if isWS {
		conn, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		defer conn.CloseNow()
		for round := 1; ; round++ {
			_, _, err := conn.Read(r.Context())
			if err != nil {
				return
			}
			event := fmt.Sprintf(`{"type":"response.completed","response":{"id":"resp_%d_%d","status":"completed","object":"response","output":[]}}`, n, round)
			if conn.Write(r.Context(), websocket.MessageText, []byte(event)) != nil {
				return
			}
		}
	}
	_, _ = io.Copy(io.Discard, r.Body)
	w.Header().Set("Content-Type", "application/json")
	if p.status != 0 {
		w.WriteHeader(p.status)
	}
	_, _ = fmt.Fprintf(w, `{"id":"resp_%d","object":"response","status":"completed","output":[]}`, n)
}

func (p *plusWireProxy) snapshot() ([]string, []string) {
	p.mu.Lock()
	defer p.mu.Unlock()
	return append([]string(nil), p.sessions...), append([]string(nil), p.transports...)
}

func configurePlusWire(t *testing.T, s *Server, nodes []string, fallback string, ws bool) map[string]any {
	t.Helper()
	cfg := map[string]any{
		"websocket_enabled": ws, "request_timezone_mode": "off", "http_fallback_before_first_event": true,
		"proxy_mode": "fixed", "fixed_proxy_url": fallback,
		"plus_proxy_pools":     []any{map[string]any{"id": "pool-a", "name": "Plus pool", "proxy_urls": nodes}},
		"plus_proxy_accounts":  []any{map[string]any{"account_id": 12, "pool_id": "pool-a"}},
		"dial_timeout_seconds": 2, "first_event_timeout_seconds": 2,
	}
	applyJSON(t, s, cacheTransportJSON(t, cfg))
	return cfg
}

func plusWireRequest(session, plan, previous string, ws bool) *scriptedStream {
	body, _ := json.Marshal(map[string]any{"model": "gpt-5", "stream": ws, "previous_response_id": previous, "input": []any{}})
	st := makeHTTPForwardStream(cacheTransportURL, map[string]string{"Content-Type": "application/json", "Authorization": "Bearer " + plusTestToken(plan, "personal"), "Chatgpt-Account-Id": "personal", "Session_id": session}, string(body))
	return st
}

func requirePlusWireSuccess(t *testing.T, s *Server, st *scriptedStream) {
	t.Helper()
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	if e := firstErrorFrame(st); e != nil {
		t.Fatalf("Forward: %s %s", e.GetCode(), e.GetMessage())
	}
	if len(st.sent) < 2 || st.sent[0].GetStart() == nil || st.sent[len(st.sent)-1].GetEnd() == nil {
		t.Fatal("missing complete response")
	}
}

func TestPlusForwardLeastBusyAndStickyWhileActive(t *testing.T) {
	a, b, fallback := newPlusWireProxy(t, "busy-a", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, false)
	first := plusWireRequest("busy-a", "plus", "", false)
	done := make(chan error, 1)
	go func() { done <- s.Forward(first) }()
	select {
	case <-a.entered:
	case <-time.After(5 * time.Second):
		t.Fatal("first session did not select first proxy")
	}
	requirePlusWireSuccess(t, s, plusWireRequest("new-b", "plus", "", false))
	requirePlusWireSuccess(t, s, plusWireRequest("busy-a", "plus", "", false))
	as, _ := a.snapshot()
	bs, _ := b.snapshot()
	fs, _ := fallback.snapshot()
	if len(as) != 2 || len(bs) != 1 || len(fs) != 0 {
		t.Fatalf("expected sticky A twice and idle B once; A=%v B=%v fallback=%v", as, bs, fs)
	}
	a.once.Do(func() { close(a.unblock) })
	if err := <-done; err != nil {
		t.Fatal(err)
	}
	if e := firstErrorFrame(first); e != nil {
		t.Fatalf("first response: %v", e)
	}
	// Once both proxies are idle, B has one bound session versus A's one;
	// activity has been released and the scheduler remains available.
	requirePlusWireSuccess(t, s, plusWireRequest("after-release", "plus", "", false))
}

func TestPlusForwardOtherPlansAndUnassignedKeepOriginalProxy(t *testing.T) {
	pool, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	cfg := configurePlusWire(t, s, []string{pool.srv.URL}, fallback.srv.URL, false)
	for _, plan := range []string{"pro", "team", "business", "enterprise", "free", "unknown", ""} {
		requirePlusWireSuccess(t, s, plusWireRequest("session-"+plan, plan, "", false))
	}
	unassigned := plusWireRequest("unassigned", "plus", "", false)
	unassigned.recv[0].GetStart().AccountId = 13
	requirePlusWireSuccess(t, s, unassigned)
	// Config validation already rejects authorization overrides, independently
	// of the runtime original-token guard.
	cfg["extra_headers"] = map[string]string{"Authorization": "Bearer " + plusTestToken("plus", "personal")}
	validation, err := s.ValidateConfig(context.Background(), &pluginv1.ValidateConfigRequest{ConfigJson: []byte(cacheTransportJSON(t, cfg))})
	if err != nil || validation.GetValid() {
		t.Fatalf("authorization override must be rejected: %v %v", validation, err)
	}
	ps, _ := pool.snapshot()
	fs, _ := fallback.snapshot()
	if len(ps) != 0 || len(fs) != 8 {
		t.Fatalf("excluded identities changed proxy: pool=%v fallback=%v", ps, fs)
	}
}

func TestPlusForwardWSRejectionFallsBackToHTTPOnTheSameNode(t *testing.T) {
	pool, other, fallback := newPlusWireProxy(t, "", true), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{pool.srv.URL, other.srv.URL}, fallback.srv.URL, true)
	st := plusWireRequest("same-session", "plus", "", true)
	requirePlusWireSuccess(t, s, st)
	_, transports := pool.snapshot()
	os, _ := other.snapshot()
	fs, _ := fallback.snapshot()
	// The upstream answered the upgrade, so the node is healthy: no failover.
	if strings.Join(transports, ",") != "websocket,http" || len(os)+len(fs) != 0 {
		t.Fatalf("fallback moved egress: pool=%v other=%v fallback=%v", transports, os, fs)
	}
}

func TestPlusForwardUnknownPreviousResponseJoinsThePool(t *testing.T) {
	a, b, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, false)
	requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "", false))
	requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "resp_1", false))
	as, _ := a.snapshot()
	bs, _ := b.snapshot()
	if len(as) != 2 || len(bs) != 0 {
		t.Fatalf("response chain moved proxy: A=%v B=%v", as, bs)
	}
	// Chains from before activation or a plugin restart use the pool too.
	requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "resp_before_activation", false))
	requirePlusWireSuccess(t, s, plusWireRequest("existing-client-session", "plus", "resp_before_activation", false))
	as, _ = a.snapshot()
	bs, _ = b.snapshot()
	fs, _ := fallback.snapshot()
	if len(as)+len(bs) != 4 || len(fs) != 0 {
		t.Fatalf("unknown chains must use the pool: A=%v B=%v fallback=%v", as, bs, fs)
	}
}

func TestPlusForwardRemovedBoundNodeMovesSession(t *testing.T) {
	a, b, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	cfg := configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, false)
	requirePlusWireSuccess(t, s, plusWireRequest("bound", "plus", "", false))
	cfg["plus_proxy_pools"] = []any{map[string]any{"id": "pool-a", "name": "changed", "proxy_urls": []string{b.srv.URL}}}
	applyJSON(t, s, cacheTransportJSON(t, cfg))
	requirePlusWireSuccess(t, s, plusWireRequest("bound", "plus", "", false))
	as, _ := a.snapshot()
	bs, _ := b.snapshot()
	fs, _ := fallback.snapshot()
	if len(as) != 1 || len(bs) != 1 || len(fs) != 0 {
		t.Fatalf("removed node did not move the session to the pool: A=%v B=%v fallback=%v", as, bs, fs)
	}
}

func TestPlusForwardFailsOverFromDeadNodeWithinRequest(t *testing.T) {
	live, fallback := newPlusWireProxy(t, "long", false), newPlusWireProxy(t, "", false)
	dead := "http://" + closedTCPAddr(t)
	s := New()
	configurePlusWire(t, s, []string{live.srv.URL, dead}, fallback.srv.URL, false)
	long := plusWireRequest("long", "plus", "", false)
	done := make(chan error, 1)
	go func() { done <- s.Forward(long) }()
	select {
	case <-live.entered:
	case <-time.After(5 * time.Second):
		t.Fatal("first session did not reach the live node")
	}
	// The dead node is idle and wins the first new session; the request must
	// transparently move to the live node, and the dead node then cools down.
	for i := 1; i <= 5; i++ {
		requirePlusWireSuccess(t, s, plusWireRequest(fmt.Sprintf("new-%d", i), "plus", "", false))
	}
	live.once.Do(func() { close(live.unblock) })
	if err := <-done; err != nil {
		t.Fatal(err)
	}
	requirePlusWireSuccess(t, s, plusWireRequest("new-1", "plus", "", false))
	ls, _ := live.snapshot()
	fs, _ := fallback.snapshot()
	if len(ls) != 7 || len(fs) != 0 {
		t.Fatalf("failover did not keep every session on the live pool node: live=%v fallback=%v", ls, fs)
	}
}

func TestPlusForwardAllNodesFailingReportsUnsentErrorAfterThreeNodes(t *testing.T) {
	for _, ws := range []bool{false, true} {
		t.Run(fmt.Sprintf("websocket=%t", ws), func(t *testing.T) {
			fallback := newPlusWireProxy(t, "", false)
			var urls []string
			var accepted []*atomic.Int32
			for range 4 {
				url, count := newPlusClosingProxy(t)
				urls, accepted = append(urls, url), append(accepted, count)
			}
			s := New()
			configurePlusWire(t, s, urls, fallback.srv.URL, ws)
			st := makeHTTPForwardStream("https://upstream.example/backend-api/codex/responses", map[string]string{
				"Content-Type": "application/json", "Authorization": "Bearer " + plusTestToken("plus", "personal"),
				"Chatgpt-Account-Id": "personal", "Session_id": "doomed",
			}, fmt.Sprintf(`{"model":"gpt-5","stream":%t,"input":[]}`, ws))
			if err := s.Forward(st); err != nil {
				t.Fatal(err)
			}
			e := firstErrorFrame(st)
			if e == nil || e.GetCode() != "PLUGIN_UPSTREAM_TRANSPORT" || e.GetRequestSent() {
				t.Fatalf("all failing nodes must report an unsent transport error: %v", e)
			}
			// At most three nodes, each dialed once: a fresh connection that
			// fails is not redialed, and a failed WebSocket dial on the last
			// node does not fall back to HTTP on that same node.
			connections := make([]int32, len(accepted))
			for i, count := range accepted {
				connections[i] = count.Load()
			}
			fs, _ := fallback.snapshot()
			if fmt.Sprint(connections) != "[1 1 1 0]" || len(fs) != 0 {
				t.Fatalf("expected one dial on each of the first three nodes and no fallback, got %v, fallback=%v", connections, fs)
			}
		})
	}
}

func TestPlusForwardPostWriteFailureNeverFailsOver(t *testing.T) {
	broken := startPlusWireProxy(t, &plusWireProxy{disconnect: true})
	other, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{broken.srv.URL, other.srv.URL}, fallback.srv.URL, false)
	st := plusWireRequest("sent", "plus", "", false)
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	e := firstErrorFrame(st)
	if e == nil || e.GetCode() != "PLUGIN_UPSTREAM_TRANSPORT" || !e.GetRequestSent() {
		t.Fatalf("a request that reached the wire must report RequestSent=true: %v", e)
	}
	bs, _ := broken.snapshot()
	os, _ := other.snapshot()
	if len(bs) != 1 || len(os) != 0 {
		t.Fatalf("a sent request was replayed on another node: broken=%v other=%v", bs, os)
	}
}

func TestPlusForwardUpstreamErrorStatusIsNotANodeFailure(t *testing.T) {
	failing := startPlusWireProxy(t, &plusWireProxy{status: http.StatusServiceUnavailable})
	other, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{failing.srv.URL, other.srv.URL}, fallback.srv.URL, false)
	st := plusWireRequest("status", "plus", "", false)
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	if e := firstErrorFrame(st); e != nil {
		t.Fatalf("an upstream status must pass through, got %s", e.GetCode())
	}
	if start := st.sent[0].GetStart(); start == nil || start.GetStatusCode() != http.StatusServiceUnavailable {
		t.Fatalf("expected the upstream 503 to pass through, got %v", st.sent[0])
	}
	os, _ := other.snapshot()
	if len(os) != 0 {
		t.Fatalf("an upstream status triggered failover: other=%v", os)
	}
}

func TestPlusForwardWebSocketFailsOverToHealthyNode(t *testing.T) {
	live, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	dead := "http://" + closedTCPAddr(t)
	s := New()
	configurePlusWire(t, s, []string{dead, live.srv.URL}, fallback.srv.URL, true)
	st := plusWireRequest("ws-failover", "plus", "", true)
	requirePlusWireSuccess(t, s, st)
	if got := st.sent[0].GetStart().GetHeaders()["X-Sub2api-Upstream-Transport"].GetValues(); strings.Join(got, ",") != "websocket-v2" {
		t.Fatalf("failover must retry the WebSocket path on the next node, got transport %v", got)
	}
	_, transports := live.snapshot()
	fs, _ := fallback.snapshot()
	if strings.Join(transports, ",") != "websocket" || len(fs) != 0 {
		t.Fatalf("unexpected egress after WebSocket failover: live=%v fallback=%v", transports, fs)
	}
	_, _ = s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(`{"websocket_enabled":false}`)})
}

func TestPlusForwardDefaultPoolCoversUnassignedPlusAccounts(t *testing.T) {
	defaultPool, assignedPool, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	applyJSON(t, s, cacheTransportJSON(t, map[string]any{
		"websocket_enabled": false, "request_timezone_mode": "off",
		"proxy_mode": "fixed", "fixed_proxy_url": fallback.srv.URL,
		"plus_proxy_pools": []any{
			map[string]any{"id": "default", "proxy_urls": []string{defaultPool.srv.URL}},
			map[string]any{"id": "assigned", "proxy_urls": []string{assignedPool.srv.URL}},
		},
		"plus_proxy_accounts":        []any{map[string]any{"account_id": 12, "pool_id": "assigned"}},
		"plus_proxy_default_pool_id": "default",
	}))
	for _, tc := range []struct {
		account int64
		plan    string
	}{{12, "plus"}, {13, "plus"}, {14, "plus"}, {13, "pro"}} {
		st := plusWireRequest(fmt.Sprintf("session-%d-%s", tc.account, tc.plan), tc.plan, "", false)
		st.recv[0].GetStart().AccountId = tc.account
		requirePlusWireSuccess(t, s, st)
	}
	ds, _ := defaultPool.snapshot()
	as, _ := assignedPool.snapshot()
	fs, _ := fallback.snapshot()
	if len(ds) != 2 || len(as) != 1 || len(fs) != 1 {
		t.Fatalf("default pool routing failed: default=%v assigned=%v fallback=%v", ds, as, fs)
	}
}

func TestPlusForwardRecordsNodeFailureWhenNoFailoverRemains(t *testing.T) {
	dead, accepted := newPlusClosingProxy(t)
	live, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	cfg := configurePlusWire(t, s, []string{dead}, fallback.srv.URL, false)
	request := func(session string) *scriptedStream {
		return makeHTTPForwardStream("https://upstream.example/backend-api/codex/responses", map[string]string{
			"Content-Type": "application/json", "Authorization": "Bearer " + plusTestToken("plus", "personal"),
			"Chatgpt-Account-Id": "personal", "Session_id": session,
		}, `{"model":"gpt-5","stream":false,"input":[]}`)
	}
	// No session: the failed request must leave no binding on the dead node,
	// so only the recorded failure can steer the next session away from it.
	st := request("")
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	if e := firstErrorFrame(st); e == nil || e.GetCode() != "PLUGIN_UPSTREAM_TRANSPORT" || e.GetRequestSent() {
		t.Fatalf("a single dead node must report an unsent transport error: %v", e)
	}
	// The failure is recorded although no failover was possible, so a new
	// session avoids the dead node even when it is listed first.
	cfg["plus_proxy_pools"] = []any{map[string]any{"id": "pool-a", "proxy_urls": []string{dead, live.srv.URL}}}
	applyJSON(t, s, cacheTransportJSON(t, cfg))
	requirePlusWireSuccess(t, s, plusWireRequest("next", "plus", "", false))
	if got := accepted.Load(); got != 1 {
		t.Fatalf("a dead node was dialed again while cooling down: %d dials", got)
	}
	if ls, _ := live.snapshot(); len(ls) != 1 {
		t.Fatalf("the new session did not use the healthy node: %v", ls)
	}
}

func TestPlusForwardRequestsWithoutSessionShareWebSocketConnections(t *testing.T) {
	pool, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{pool.srv.URL}, fallback.srv.URL, true)
	for range 40 {
		requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "", true))
	}
	// Requests without a session reuse one idle connection instead of each
	// leaving its own idle connection behind.
	if _, transports := pool.snapshot(); len(transports) != 1 {
		t.Fatalf("requests without a session opened %d WebSocket connections", len(transports))
	}
	_, _ = s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(`{"websocket_enabled":false}`)})
}

func TestPlusForwardKeepsEachSessionWebSocketForContinuations(t *testing.T) {
	pool, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{pool.srv.URL}, fallback.srv.URL, true)
	responseID := func(st *scriptedStream) string {
		t.Helper()
		requirePlusWireSuccess(t, s, st)
		for _, frame := range sseDataFrames(t, &st.fakeForwardStream) {
			var event struct {
				Response struct {
					ID string `json:"id"`
				} `json:"response"`
			}
			if json.Unmarshal([]byte(frame), &event) == nil && event.Response.ID != "" {
				return event.Response.ID
			}
		}
		t.Fatal("response ID missing")
		return ""
	}
	first := responseID(plusWireRequest("session-1", "plus", "", true))
	for i := 2; i <= 6; i++ {
		responseID(plusWireRequest(fmt.Sprintf("session-%d", i), "plus", "", true))
	}
	// More sessions than the per-bucket idle limit must not close session 1's
	// connection: the continuation reuses it (round 2 on connection 1).
	if next := responseID(plusWireRequest("session-1", "plus", first, true)); next != "resp_1_2" {
		t.Fatalf("continuation re-handshaked instead of reusing its connection: %s", next)
	}
	if _, transports := pool.snapshot(); len(transports) != 6 {
		t.Fatalf("expected 6 WebSocket handshakes, got %d", len(transports))
	}
	_, _ = s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(`{"websocket_enabled":false}`)})
}

type plusContextStream struct {
	*scriptedStream
	ctx context.Context
}

func (s *plusContextStream) Context() context.Context { return s.ctx }

func TestPlusForwardCancellationReleasesActiveLoad(t *testing.T) {
	a, b, fallback := newPlusWireProxy(t, "cancel-a", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, false)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	first := &plusContextStream{scriptedStream: plusWireRequest("cancel-a", "plus", "", false), ctx: ctx}
	done := make(chan error, 1)
	go func() { done <- s.Forward(first) }()
	select {
	case <-a.entered:
	case <-time.After(5 * time.Second):
		t.Fatal("cancellable request did not reach A")
	}
	requirePlusWireSuccess(t, s, plusWireRequest("b-1", "plus", "", false))
	requirePlusWireSuccess(t, s, plusWireRequest("b-2", "plus", "", false))
	cancel()
	select {
	case <-done:
	case <-time.After(5 * time.Second):
		t.Fatal("cancelled request did not return")
	}
	// A has fewer bound sessions; it wins only if the cancelled active lease
	// was released. A leaked request would incorrectly force this onto B.
	requirePlusWireSuccess(t, s, plusWireRequest("after-cancel", "plus", "", false))
	as, _ := a.snapshot()
	bs, _ := b.snapshot()
	if len(as) != 2 || len(bs) != 2 {
		t.Fatalf("cancellation leaked active load: A=%v B=%v", as, bs)
	}
}

func TestPlusTestConfigClarifiesStructuralValidation(t *testing.T) {
	s := New()
	cfg := map[string]any{"request_timezone_mode": "off", "plus_proxy_pools": []any{map[string]any{"id": "pool", "name": "test", "proxy_urls": []string{"http://127.0.0.1:1"}}}}
	resp, err := s.TestConfig(context.Background(), &pluginv1.TestConfigRequest{ConfigJson: []byte(cacheTransportJSON(t, cfg))})
	if err != nil || !resp.GetSuccess() || !strings.Contains(resp.GetMessage(), "未逐节点联网探测") {
		t.Fatalf("pool test must not claim live health: %v %v", resp, err)
	}
}

func TestPlusForwardWSUsesPoolNotGlobalOrInvalidAccountProxy(t *testing.T) {
	pool, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{pool.srv.URL}, fallback.srv.URL, true)
	st := plusWireRequest("ws-a", "plus", "", true)
	st.recv[0].GetStart().ProxyUrl = "not a valid account proxy"
	requirePlusWireSuccess(t, s, st)
	_, transports := pool.snapshot()
	fs, _ := fallback.snapshot()
	if strings.Join(transports, ",") != "websocket" || len(fs) != 0 {
		t.Fatalf("pool precedence failed: pool=%v fallback=%v", transports, fs)
	}
	// Retire idle websocket so the local test server can shut down promptly.
	_, _ = s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(`{"websocket_enabled":false}`)})
}
