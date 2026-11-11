package pluginserver

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"slices"
	"sync"
	"testing"
	"time"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

type scopedWSCall struct {
	conn      int
	handshake http.Header
	payload   map[string]json.RawMessage
}

type scopedWSUpstream struct {
	server *httptest.Server
	mu     sync.Mutex
	conns  []*websocket.Conn
	calls  []scopedWSCall
	ready  chan struct{}
}

func newScopedWSUpstream(t *testing.T, parallel int) *scopedWSUpstream {
	t.Helper()
	u := &scopedWSUpstream{ready: make(chan struct{})}
	u.server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		u.mu.Lock()
		u.conns = append(u.conns, c)
		connNo := len(u.conns)
		if connNo == parallel {
			close(u.ready)
		}
		u.mu.Unlock()

		for round := 1; ; round++ {
			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			_, body, err := c.Read(ctx)
			cancel()
			if err != nil {
				return
			}
			var payload map[string]json.RawMessage
			if json.Unmarshal(body, &payload) != nil {
				return
			}
			id := fmt.Sprintf("resp_scope_c%d_r%d", connNo, round)
			u.mu.Lock()
			u.calls = append(u.calls, scopedWSCall{connNo, r.Header.Clone(), payload})
			u.mu.Unlock()
			if round == 1 && parallel > 0 {
				select {
				case <-u.ready:
				case <-time.After(5 * time.Second):
					return
				}
			}
			for _, event := range expandRound(realEvents, id) {
				ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
				err := c.Write(ctx, websocket.MessageText, []byte(event))
				cancel()
				if err != nil {
					return
				}
			}
		}
	}))
	t.Cleanup(func() {
		u.mu.Lock()
		conns := slices.Clone(u.conns)
		u.mu.Unlock()
		for _, c := range conns {
			c.CloseNow()
		}
		u.server.Close()
	})
	return u
}

func (u *scopedWSUpstream) snapshot() []scopedWSCall {
	u.mu.Lock()
	defer u.mu.Unlock()
	return slices.Clone(u.calls)
}

func forwardScopedRequest(t *testing.T, s *Server, u *scopedWSUpstream, headers map[string]string, fields map[string]any) string {
	t.Helper()
	body := map[string]any{
		"model": "gpt-6.1-sol", "stream": true, "store": false,
		"input": []any{map[string]any{"role": "user", "content": "hi"}},
	}
	for key, value := range fields {
		if value == nil {
			delete(body, key)
		} else {
			body[key] = value
		}
	}
	encoded, err := json.Marshal(body)
	if err != nil {
		t.Fatal(err)
	}
	st := newResponsesRequest(u.server.URL, "")
	start := st.recv[0].GetStart()
	for name, value := range headers {
		start.Headers[name] = &pluginv1.HeaderValues{Values: []string{value}}
	}
	start.ContentLength = int64(len(encoded))
	st.recv[1] = &pluginv1.ForwardRequest{Frame: &pluginv1.ForwardRequest_BodyChunk{BodyChunk: encoded}}
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	var ended, ws bool
	var id string
	for _, frame := range st.sent {
		if e := frame.GetError(); e != nil {
			t.Fatalf("Forward: %s: %s", e.GetCode(), e.GetMessage())
		}
		if start := frame.GetStart(); start != nil {
			ws = slices.Equal(start.GetHeaders()["X-Sub2api-Upstream-Transport"].GetValues(), []string{"websocket-v2"})
		}
		ended = ended || frame.GetEnd() != nil
	}
	for _, event := range sseDataFrames(t, &st.fakeForwardStream) {
		_, responseID, err := parseEvent([]byte(event))
		if err != nil {
			t.Fatal(err)
		}
		if responseID != "" {
			id = responseID
		}
	}
	if !ended || !ws || id == "" {
		t.Fatalf("incomplete WS response: ended=%v ws=%v id=%q", ended, ws, id)
	}
	return id
}

func TestForwardWebSocketSubagentIsolation(t *testing.T) {
	for _, identity := range []string{"session_id", "conversation_id", "prompt_cache_key", "header_thread", "body_thread", "embedded_thread", "window_id"} {
		t.Run(identity, func(t *testing.T) {
			u := newScopedWSUpstream(t, 3)
			s := New()
			request := func(child string, turn int) {
				headers := map[string]string{"session_id": "parent", "conversation_id": "parent"}
				fields := map[string]any{
					"prompt_cache_key": "shared-parent-cache",
					"input":            []any{map[string]any{"role": "user", "content": child}},
				}
				switch identity {
				case "session_id", "conversation_id":
					headers[identity] = child
				case "prompt_cache_key":
					fields[identity] = child
				case "header_thread":
					headers["X-Codex-Turn-Metadata"] = fmt.Sprintf(`{"thread_id":%q,"parent_thread_id":"parent","turn_id":%d}`, child, turn)
				case "body_thread":
					fields["client_metadata"] = map[string]any{"thread_id": child, "turn_id": turn}
				case "embedded_thread":
					fields["client_metadata"] = map[string]any{"x-codex-turn-metadata": fmt.Sprintf(`{"thread_id":%q,"turn_id":%d}`, child, turn)}
				case "window_id":
					headers["X-Codex-Window-Id"] = child
				}
				forwardScopedRequest(t, s, u, headers, fields)
			}
			children := []string{"child-A", "child-B", "child-C"}
			var wg sync.WaitGroup
			for _, child := range children {
				wg.Add(1)
				go func() {
					defer wg.Done()
					request(child, 1)
				}()
			}
			wg.Wait()
			if t.Failed() {
				return
			}
			first := make(map[string]scopedWSCall)
			for _, call := range u.snapshot() {
				var input []struct {
					Content string `json:"content"`
				}
				if err := json.Unmarshal(call.payload["input"], &input); err != nil || len(input) != 1 {
					t.Fatalf("invalid input: %s", call.payload["input"])
				}
				first[input[0].Content] = call
			}
			if len(first) != 3 {
				t.Fatalf("expected three initial child requests, got %d", len(first))
			}
			for _, child := range []string{"child-A", "child-B", "child-C", "child-A"} {
				request(child, 2)
				calls := u.snapshot()
				last := calls[len(calls)-1]
				if last.conn != first[child].conn {
					t.Errorf("%s followup reused connection %d, expected its original connection %d", child, last.conn, first[child].conn)
				}
				if identity == "session_id" || identity == "conversation_id" {
					if got := last.handshake.Get(identity); got != child {
						t.Errorf("%s handshake=%q, want %q", identity, got, child)
					}
				}
				var input []struct {
					Content string `json:"content"`
				}
				_ = json.Unmarshal(last.payload["input"], &input)
				if len(input) != 1 || input[0].Content != child {
					t.Errorf("child input changed: %s", last.payload["input"])
				}
				wantCache := "shared-parent-cache"
				if identity == "prompt_cache_key" {
					wantCache = child
				}
				if got := scopeString(last.payload["prompt_cache_key"]); got != wantCache {
					t.Errorf("cache key changed: %q, want %q", got, wantCache)
				}
			}
		})
	}
}

func TestForwardWebSocketModelAndRoutingIsolation(t *testing.T) {
	for _, dimension := range []string{"model", "service_tier", "routing_hint"} {
		t.Run(dimension, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			for _, value := range []string{"a", "b", "a"} {
				headers := map[string]string{"session_id": "session"}
				fields := map[string]any{"prompt_cache_key": "cache"}
				if dimension == "routing_hint" {
					headers["X-Codex-Routing-Hint"] = "model=" + value
				} else {
					fields[dimension] = value
				}
				forwardScopedRequest(t, s, u, headers, fields)
			}
			calls := u.snapshot()
			if calls[0].conn == calls[1].conn || calls[0].conn != calls[2].conn {
				t.Fatalf("different %s must isolate, repeated value must reuse: connections=%v", dimension, []int{calls[0].conn, calls[1].conn, calls[2].conn})
			}
		})
	}
}

func TestForwardWebSocketConflictingThreadSources(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	s.cfg.ExtraHeaders = map[string]string{"session_id": "configured-parent"}
	for _, child := range []string{"child-A", "child-B", "child-A"} {
		forwardScopedRequest(t, s, u, map[string]string{
			"session_id":            "parent",
			"X-Codex-Turn-Metadata": `{"thread_id":"parent"}`,
		}, map[string]any{
			"prompt_cache_key": "shared",
			"client_metadata":  map[string]any{"thread_id": child},
		})
	}
	calls := u.snapshot()
	for _, call := range calls {
		if got := call.handshake.Get("session_id"); got != "configured-parent" {
			t.Errorf("extra_headers precedence changed: session_id=%q", got)
		}
	}
	if calls[0].conn == calls[1].conn || calls[0].conn != calls[2].conn {
		t.Fatalf("parent header must not hide child body thread: connections=%v", []int{calls[0].conn, calls[1].conn, calls[2].conn})
	}
}

func TestForwardWebSocketPreviousResponseCannotCrossScope(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	id := forwardScopedRequest(t, s, u, nil, map[string]any{"prompt_cache_key": "child-A"})
	forwardScopedRequest(t, s, u, nil, map[string]any{"prompt_cache_key": "child-B", "previous_response_id": id})
	calls := u.snapshot()
	if calls[0].conn == calls[1].conn {
		t.Fatal("previous_response_id bypassed child scope isolation")
	}
}

func TestForwardWebSocketContinuationMayOmitScopeFields(t *testing.T) {
	for _, omitted := range []string{"model", "prompt_cache_key", "service_tier", "header_thread", "body_thread", "embedded_thread", "all"} {
		t.Run(omitted, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			headers := map[string]string{"session_id": "parent", "X-Codex-Turn-Metadata": `{"thread_id":"child-A"}`}
			fields := map[string]any{
				"model": "gpt-6.1-sol", "prompt_cache_key": "cache-A", "service_tier": "priority",
				"client_metadata": map[string]any{
					"thread_id": "child-A", "x-codex-turn-metadata": map[string]any{"thread_id": "child-A"},
				},
			}
			id := forwardScopedRequest(t, s, u, headers, fields)
			forwardScopedRequest(t, s, u, map[string]string{"session_id": "parent"}, map[string]any{"prompt_cache_key": "cache-B"})
			fields["previous_response_id"] = id
			metadata := fields["client_metadata"].(map[string]any)
			switch omitted {
			case "header_thread":
				delete(headers, "X-Codex-Turn-Metadata")
			case "body_thread":
				delete(metadata, "thread_id")
			case "embedded_thread":
				delete(metadata, "x-codex-turn-metadata")
			case "all":
				fields = map[string]any{"model": nil, "previous_response_id": id}
				delete(headers, "X-Codex-Turn-Metadata")
			default:
				fields[omitted] = nil
			}
			forwardScopedRequest(t, s, u, headers, fields)
			calls := u.snapshot()
			if calls[2].conn != calls[0].conn {
				t.Fatalf("omitted %s lost exact previous-response connection: first=%d continuation=%d", omitted, calls[0].conn, calls[2].conn)
			}
			if got := scopeString(calls[2].payload["previous_response_id"]); got != id {
				t.Fatalf("continuation payload changed previous ID: %q", got)
			}
		})
	}
}

func TestForwardWebSocketContinuationRejectsConflictingScope(t *testing.T) {
	for _, field := range []string{"model", "service_tier", "prompt_cache_key", "header_thread", "body_thread", "embedded_thread"} {
		t.Run(field, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			headers := map[string]string{"session_id": "parent", "X-Codex-Turn-Metadata": `{"thread_id":"child-A"}`}
			id := forwardScopedRequest(t, s, u, headers, map[string]any{
				"prompt_cache_key": "cache-A", "service_tier": "priority",
				"client_metadata": map[string]any{"thread_id": "child-A", "x-codex-turn-metadata": map[string]any{"thread_id": "child-A"}},
			})
			fields := map[string]any{"previous_response_id": id}
			switch field {
			case "header_thread":
				headers["X-Codex-Turn-Metadata"] = `{"thread_id":"child-B"}`
			case "body_thread":
				fields["client_metadata"] = map[string]any{"thread_id": "child-B"}
			case "embedded_thread":
				fields["client_metadata"] = map[string]any{"x-codex-turn-metadata": map[string]any{"thread_id": "child-B"}}
			default:
				fields[field] = "conflicting-value"
			}
			forwardScopedRequest(t, s, u, headers, fields)
			calls := u.snapshot()
			if calls[0].conn == calls[1].conn {
				t.Fatalf("exact previous ID bypassed explicit %s conflict", field)
			}
		})
	}
}

func TestForwardWebSocketMissingScopeDoesNotRelaxMRU(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	forwardScopedRequest(t, s, u, nil, map[string]any{"prompt_cache_key": "child-A"})
	forwardScopedRequest(t, s, u, nil, nil)
	calls := u.snapshot()
	if calls[0].conn == calls[1].conn {
		t.Fatal("scope omission without exact previous ID relaxed MRU isolation")
	}
}

func TestForwardWebSocketScopePreservesNonemptyStrings(t *testing.T) {
	for _, field := range []string{"prompt_cache_key", "model", "service_tier"} {
		t.Run(field, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			for _, value := range []string{"child-A", " child-A ", "child-A"} {
				forwardScopedRequest(t, s, u, nil, map[string]any{field: value})
			}
			calls := u.snapshot()
			if calls[0].conn == calls[1].conn || calls[0].conn != calls[2].conn {
				t.Fatalf("nonempty %s values were normalized into one identity: connections=%v", field, []int{calls[0].conn, calls[1].conn, calls[2].conn})
			}
		})
	}
}

func TestForwardWebSocketMalformedMetadataKeepsFlow(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	for _, value := range []any{nil, "invalid", 7, map[string]any{"thread_id": 7}, map[string]any{"x-codex-turn-metadata": "{invalid"}} {
		forwardScopedRequest(t, s, u, map[string]string{"X-Codex-Turn-Metadata": "{invalid"}, map[string]any{"client_metadata": value})
	}
	for _, call := range u.snapshot() {
		if call.conn != 1 {
			t.Errorf("invalid optional metadata fragmented stable connection: %d", call.conn)
		}
	}
}
