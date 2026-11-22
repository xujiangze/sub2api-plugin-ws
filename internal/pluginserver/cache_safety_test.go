package pluginserver

import (
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

type gatedCacheStream struct {
	*scriptedStream
	once    sync.Once
	started chan struct{}
	resume  chan struct{}
	calls   int
}

func (s *gatedCacheStream) Recv() (*pluginv1.ForwardRequest, error) {
	s.calls++
	if s.calls == 2 {
		s.once.Do(func() { close(s.started) })
		<-s.resume
	}
	return s.scriptedStream.Recv()
}

func TestCacheConfigGenerationStaysWithInFlightSnapshot(t *testing.T) {
	model := "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	response := cacheTransportResponse("resp_before_toggle", model, "completed")
	u := newCacheTransportUpstream(t, cacheTransportReply{body: response}, cacheTransportReply{body: cacheTransportResponse("resp_after_toggle", model, "completed")})
	s := New()
	configureCacheTransport(t, s, u, false, true)
	st := &gatedCacheStream{
		scriptedStream: cacheTransportRequest(cacheTransportBody(t, model, instructions, "", false, 1)),
		started:        make(chan struct{}), resume: make(chan struct{}),
	}
	finished := make(chan error, 1)
	go func() { finished <- s.Forward(st) }()
	select {
	case <-st.started:
	case <-time.After(5 * time.Second):
		t.Fatal("request never reached the post-snapshot body gate")
	}
	configureCacheTransport(t, s, u, false, false)
	configureCacheTransport(t, s, u, false, true)
	close(st.resume)
	if err := <-finished; err != nil {
		t.Fatal(err)
	}
	requireCacheTransportResponse(t, st.scriptedStream, response, false)
	next := cacheTransportBody(t, model, instructions, "resp_before_toggle", false, 2)
	cacheTransportForward(t, s, next)
	requireCacheTransportUnchanged(t, u.snapshot(t, 2)[1], next)
}

func TestCacheRewritePreservesOriginalLengthValidation(t *testing.T) {
	s := New()
	applyJSON(t, s, `{"websocket_enabled":false,"gpt62_cache_default_instructions":true,"request_timezone_mode":"off"}`)
	body := cacheTransportBody(t, "gpt-6.2-sol", cacheTransportFixture(t, "gpt-6.2-sol"), "", false, 1)
	st := cacheTransportRequest(body)
	st.recv[0].GetStart().ContentLength++
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	err := firstErrorFrame(st)
	if err == nil || err.GetCode() != "PLUGIN_PROXY" || err.GetRequestSent() {
		t.Fatalf("original invalid Content-Length must fail before send: %+v", err)
	}
}

func TestCacheRewriteAndTimezoneShareCurrentRequestBody(t *testing.T) {
	model := "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	u := newCacheTransportUpstream(t, cacheTransportReply{body: cacheTransportResponse("resp_tz", model, "completed")})
	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"gpt62_cache_default_instructions":true,"request_timezone_mode":"fixed","fixed_request_timezone":"Asia/Tokyo","proxy_mode":"fixed","fixed_proxy_url":%q}`, u.srv.URL))
	body := cacheTransportBody(t, model, instructions, "", false, 1)
	body = cacheTransportWithFields(t, body, map[string]any{"input": []any{map[string]any{"role": "user", "content": "<environment_context><timezone>Asia/Shanghai</timezone></environment_context>"}}})
	st := cacheTransportForward(t, s, body)
	if err := firstErrorFrame(st); err != nil {
		t.Fatal(err)
	}
	want := cacheTransportWithFields(t, body, map[string]any{"input": []any{map[string]any{"role": "user", "content": "<environment_context><timezone>Asia/Tokyo</timezone></environment_context>"}}})
	requireCacheTransportRewrite(t, u.snapshot(t, 1)[0], want, instructions, true)
}

func TestCacheHTTPRedirectDoesNotProveOriginalResponseChain(t *testing.T) {
	var mu sync.Mutex
	var calls [][]byte
	// A 307 preserves the request body but may change upstream identity. It must
	// not turn an observation at the redirected URL into proof at the old URL.
	redirected := 0
	proxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		body, err := io.ReadAll(r.Body)
		if err != nil {
			t.Error(err)
			return
		}
		mu.Lock()
		calls = append(calls, body)
		mu.Unlock()
		if r.URL.Host == "upstream.example" {
			mu.Lock()
			redirected++
			n := redirected
			mu.Unlock()
			if n == 1 {
				w.Header().Set("Location", "http://other.example/backend-api/codex/responses")
				w.WriteHeader(http.StatusTemporaryRedirect)
				return
			}
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(cacheTransportResponse("resp_redirect", "gpt-6.2-sol", "completed")))
	}))
	defer proxy.Close()
	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"gpt62_cache_default_instructions":true,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":%q}`, proxy.URL))
	instructions := cacheTransportFixture(t, "gpt-6.2-sol")
	st := cacheTransportForward(t, s, cacheTransportBody(t, "gpt-6.2-sol", instructions, "", false, 1))
	if err := firstErrorFrame(st); err != nil {
		t.Fatal(err)
	}
	next := cacheTransportBody(t, "gpt-6.2-sol", instructions, "resp_redirect", false, 2)
	st = cacheTransportForward(t, s, next)
	if err := firstErrorFrame(st); err != nil {
		t.Fatal(err)
	}
	mu.Lock()
	defer mu.Unlock()
	if len(calls) != 3 || string(calls[2]) != next {
		t.Fatal("redirected response must not authorize deleting the original upstream's default")
	}
}
