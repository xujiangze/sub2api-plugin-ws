package pluginserver

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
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
}

func newPlusWireProxy(t *testing.T, block string, rejectWS bool) *plusWireProxy {
	t.Helper()
	p := &plusWireProxy{blockSession: block, entered: make(chan struct{}), unblock: make(chan struct{}), rejectWS: rejectWS}
	p.srv = httptest.NewServer(http.HandlerFunc(p.serve))
	t.Cleanup(func() { p.once.Do(func() { close(p.unblock) }); p.srv.Close() })
	return p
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

func TestPlusForwardWSToHTTPFallbackKeepsPoolAndSentContract(t *testing.T) {
	pool, fallback := newPlusWireProxy(t, "", true), newPlusWireProxy(t, "", false)
	s := New()
	configurePlusWire(t, s, []string{pool.srv.URL}, fallback.srv.URL, true)
	st := plusWireRequest("same-session", "plus", "", true)
	requirePlusWireSuccess(t, s, st)
	_, transports := pool.snapshot()
	fs, _ := fallback.snapshot()
	if strings.Join(transports, ",") != "websocket,http" || len(fs) != 0 {
		t.Fatalf("fallback moved egress: pool=%v fallback=%v", transports, fs)
	}
}

func TestPlusForwardPreviousResponseRecoversAnonymousBinding(t *testing.T) {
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
	unknown := plusWireRequest("", "plus", "resp_before_activation", false)
	requirePlusWireSuccess(t, s, unknown)
	requirePlusWireSuccess(t, s, plusWireRequest("existing-client-session", "plus", "resp_before_activation", false))
	fs, _ := fallback.snapshot()
	if len(fs) != 2 {
		t.Fatalf("unknown old chain must keep original proxy: %v", fs)
	}
}

func TestPlusForwardRejectsRemovedBoundNodeWithoutSending(t *testing.T) {
	a, b, fallback := newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false), newPlusWireProxy(t, "", false)
	s := New()
	cfg := configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, false)
	requirePlusWireSuccess(t, s, plusWireRequest("bound", "plus", "", false))
	cfg["plus_proxy_pools"] = []any{map[string]any{"id": "pool-a", "name": "changed", "proxy_urls": []string{b.srv.URL}}}
	applyJSON(t, s, cacheTransportJSON(t, cfg))
	st := plusWireRequest("bound", "plus", "", false)
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	e := firstErrorFrame(st)
	if e == nil || e.GetCode() != "PLUGIN_PLUS_PROXY_POOL" || e.GetRequestSent() {
		t.Fatalf("removed bound egress must fail before sending: %v", e)
	}
	bs, _ := b.snapshot()
	fs, _ := fallback.snapshot()
	if len(bs)+len(fs) != 0 {
		t.Fatal("bound session silently changed egress")
	}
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
