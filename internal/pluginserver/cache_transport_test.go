package pluginserver

import (
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"reflect"
	"strconv"
	"strings"
	"sync"
	"testing"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

const cacheTransportURL = "http://upstream.example/backend-api/codex/responses"

// These tests enter through Forward/ApplyConfig and observe real wire requests.
// The local proxy is also the upstream: no DNS or non-local network is needed,
// and the logical HTTP URL deliberately has no explicit port.
type cacheTransportCall struct {
	transport     string
	body          []byte
	contentLength int64
	header        http.Header
	path          string
	host          string
}

type cacheTransportReply struct {
	body        string
	contentType string
	status      int
	events      []string
	disconnect  bool
	shortBody   bool
}

type cacheTransportUpstream struct {
	t     *testing.T
	srv   *httptest.Server
	mu    sync.Mutex
	calls []cacheTransportCall
	conns []*websocket.Conn
	next  []cacheTransportReply
}

func newCacheTransportUpstream(t *testing.T, replies ...cacheTransportReply) *cacheTransportUpstream {
	t.Helper()
	u := &cacheTransportUpstream{t: t, next: replies}
	u.srv = httptest.NewServer(http.HandlerFunc(u.serveHTTP))
	t.Cleanup(func() {
		u.mu.Lock()
		conns := append([]*websocket.Conn(nil), u.conns...)
		u.mu.Unlock()
		for _, conn := range conns {
			_ = conn.CloseNow()
		}
		u.srv.Close()
	})
	return u
}

func (u *cacheTransportUpstream) record(call cacheTransportCall) cacheTransportReply {
	u.mu.Lock()
	defer u.mu.Unlock()
	u.calls = append(u.calls, call)
	if len(u.next) == 0 {
		u.t.Errorf("unexpected %s upstream request", call.transport)
		return cacheTransportReply{status: http.StatusInternalServerError, disconnect: true}
	}
	reply := u.next[0]
	u.next = u.next[1:]
	return reply
}

func (u *cacheTransportUpstream) snapshot(t *testing.T, want int) []cacheTransportCall {
	t.Helper()
	u.mu.Lock()
	defer u.mu.Unlock()
	if len(u.calls) != want {
		t.Fatalf("upstream received %d requests, want %d", len(u.calls), want)
	}
	return append([]cacheTransportCall(nil), u.calls...)
}

func (u *cacheTransportUpstream) serveHTTP(w http.ResponseWriter, r *http.Request) {
	if strings.EqualFold(r.Header.Get("Upgrade"), "websocket") {
		conn, err := websocket.Accept(w, r, nil)
		if err != nil {
			u.t.Errorf("accept websocket: %v", err)
			return
		}
		defer conn.CloseNow()
		conn.SetReadLimit(1 << 20)
		u.mu.Lock()
		u.conns = append(u.conns, conn)
		u.mu.Unlock()
		for {
			_, body, err := conn.Read(r.Context())
			if err != nil {
				return
			}
			reply := u.record(cacheTransportCall{transport: "websocket", body: body, header: r.Header.Clone(), path: r.URL.Path, host: r.Host})
			for _, event := range reply.events {
				if err := conn.Write(r.Context(), websocket.MessageText, []byte(event)); err != nil {
					u.t.Errorf("write websocket event: %v", err)
					return
				}
			}
			if reply.disconnect {
				return
			}
		}
	}
	body, err := io.ReadAll(r.Body)
	if err != nil {
		u.t.Errorf("read HTTP request: %v", err)
		return
	}
	if r.Method != http.MethodPost {
		u.t.Errorf("HTTP method = %s, want POST", r.Method)
	}
	reply := u.record(cacheTransportCall{transport: "http", body: body, contentLength: r.ContentLength, header: r.Header.Clone(), path: r.URL.Path, host: r.Host})
	contentType := reply.contentType
	if contentType == "" {
		contentType = "application/json"
	}
	w.Header().Set("Content-Type", contentType)
	length := len(reply.body)
	if reply.shortBody {
		length += 17 // A valid terminal followed by a transport read failure is not success.
	}
	w.Header().Set("Content-Length", strconv.Itoa(length))
	status := reply.status
	if status == 0 {
		status = http.StatusOK
	}
	w.WriteHeader(status)
	_, _ = io.WriteString(w, reply.body)
}

func configureCacheTransport(t *testing.T, s *Server, u *cacheTransportUpstream, ws, enabled bool) {
	t.Helper()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":%t,"gpt62_cache_default_instructions":%t,"http_fallback_before_first_event":true,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":%q,"dial_timeout_seconds":2,"first_event_timeout_seconds":2,"event_read_timeout_seconds":2}`, ws, enabled, u.srv.URL))
}

func cacheTransportFixture(t *testing.T, model string) string {
	t.Helper()
	body, err := os.ReadFile("../codexcache/testdata/" + model + ".txt")
	if err != nil {
		t.Fatal(err)
	}
	return string(body)
}

func cacheTransportJSON(t *testing.T, value any) string {
	t.Helper()
	body, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	return string(body)
}

func cacheTransportBody(t *testing.T, model, instructions, previous string, stream bool, turn int) string {
	t.Helper()
	body := map[string]any{
		"model": model, "instructions": instructions, "stream": stream, "store": false,
		"input": []any{map[string]any{"role": "user", "content": []any{map[string]any{"type": "input_text", "text": fmt.Sprintf("turn %d 世界", turn)}}}},
	}
	if previous != "" {
		body["previous_response_id"] = previous
	}
	return cacheTransportJSON(t, body)
}

func cacheTransportWithFields(t *testing.T, body string, fields map[string]any) string {
	t.Helper()
	var object map[string]any
	if err := json.Unmarshal([]byte(body), &object); err != nil {
		t.Fatal(err)
	}
	for key, value := range fields {
		object[key] = value
	}
	return cacheTransportJSON(t, object)
}

func cacheTransportResponse(id, model, status string) string {
	return fmt.Sprintf(`{ "id":%q,"object":"response","model":%q,"status":%q,"output":[{"type":"message","role":"assistant","content":[{"type":"output_text","text":"你好"}]}],"usage":{"input_tokens":345,"input_tokens_details":{"cached_tokens":256},"output_tokens":13,"total_tokens":358} }`, id, model, status)
}

func cacheTransportEvent(event, id, model, status string) string {
	return fmt.Sprintf(`{"type":%q,"response":%s}`, event, cacheTransportResponse(id, model, status))
}

func cacheTransportRequest(body string) *scriptedStream {
	return makeHTTPForwardStream(cacheTransportURL, map[string]string{
		"Content-Type": "application/json", "Content-Length": strconv.Itoa(len(body)), "Authorization": "Bearer cache-test",
	}, body)
}

func cacheTransportForward(t *testing.T, s *Server, body string) *scriptedStream {
	t.Helper()
	st := cacheTransportRequest(body)
	if err := s.Forward(st); err != nil {
		t.Fatalf("Forward: %v", err)
	}
	return st
}

func requireCacheTransportResponse(t *testing.T, st *scriptedStream, want string, ws bool, wantStatus ...int) {
	t.Helper()
	status := http.StatusOK
	if len(wantStatus) != 0 {
		status = wantStatus[0]
	}
	if err := firstErrorFrame(st); err != nil {
		t.Fatalf("Forward error: %s %s", err.GetCode(), err.GetMessage())
	}
	var body strings.Builder
	var start *pluginv1.ForwardResponseStart
	var end *pluginv1.ForwardResponseEnd
	for _, frame := range st.sent {
		if frame.GetStart() != nil {
			start = frame.GetStart()
		}
		if frame.GetEnd() != nil {
			end = frame.GetEnd()
		}
		body.Write(frame.GetBodyChunk())
	}
	if start == nil || int(start.GetStatusCode()) != status || end == nil {
		t.Fatalf("want complete %d response, start=%v end=%v", status, start, end)
	}
	transport := start.GetHeaders()["X-Sub2api-Upstream-Transport"].GetValues()
	if ws && !reflect.DeepEqual(transport, []string{"websocket-v2"}) || !ws && len(transport) != 0 {
		t.Fatalf("unexpected upstream transport %v (websocket=%t)", transport, ws)
	}
	if got := body.String(); got != want {
		t.Fatalf("response bytes (including usage) changed:\n got %s\nwant %s", got, want)
	}
	if end.GetBytesReceived() != int64(len(want)) {
		t.Fatalf("BytesReceived=%d, want %d", end.GetBytesReceived(), len(want))
	}
}

func requireCacheTransportReadFailure(t *testing.T, st *scriptedStream, wantBody, wantCode string) {
	t.Helper()
	err := firstErrorFrame(st)
	if err == nil || err.GetCode() != wantCode || !err.GetRequestSent() {
		t.Fatalf("want %s with RequestSent=true, got %v", wantCode, err)
	}
	var body strings.Builder
	for _, frame := range st.sent {
		body.Write(frame.GetBodyChunk())
		if frame.GetEnd() != nil {
			t.Fatal("read failure must not send successful End")
		}
	}
	if body.String() != wantBody {
		t.Fatal("read failure must preserve upstream bytes already received")
	}
}

func requireCacheTransportRewrite(t *testing.T, call cacheTransportCall, original, instructions string, prepend bool) {
	t.Helper()
	var got, want map[string]any
	if err := json.Unmarshal(call.body, &got); err != nil {
		t.Fatalf("wire body: %v", err)
	}
	if err := json.Unmarshal([]byte(original), &want); err != nil {
		t.Fatal(err)
	}
	if got["instructions"] != "" {
		t.Fatalf("wire instructions not cleared (transport=%s)", call.transport)
	}
	want["instructions"] = ""
	if prepend {
		prefix := map[string]any{"role": "developer", "content": []any{map[string]any{"type": "input_text", "text": instructions}}}
		want["input"] = append([]any{prefix}, want["input"].([]any)...)
	}
	if call.transport == "websocket" {
		want["type"] = "response.create"
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("wire body did not preserve request fields or expected input prefix (transport=%s, prepend=%t)", call.transport, prepend)
	}
	if call.transport == "http" {
		requireCacheTransportLength(t, call)
	}
}

func requireCacheTransportUnchanged(t *testing.T, call cacheTransportCall, original string) {
	t.Helper()
	if call.transport == "http" {
		if string(call.body) != original {
			t.Fatal("ineligible HTTP body must pass through byte-for-byte")
		}
		requireCacheTransportLength(t, call)
		return
	}
	var got, want map[string]any
	if err := json.Unmarshal(call.body, &got); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal([]byte(original), &want); err != nil {
		t.Fatal(err)
	}
	want["type"] = "response.create" // The pre-existing WS envelope is not a cache rewrite.
	if !reflect.DeepEqual(got, want) {
		t.Fatal("ineligible WS request changed beyond the response.create envelope")
	}
}

func requireCacheTransportLength(t *testing.T, call cacheTransportCall) {
	t.Helper()
	if call.contentLength != int64(len(call.body)) || call.header.Get("Content-Length") != strconv.Itoa(len(call.body)) {
		t.Fatalf("wire Content-Length=%d header=%q, actual body=%d", call.contentLength, call.header.Get("Content-Length"), len(call.body))
	}
}

func TestCacheTransportHTTPFirstTurn(t *testing.T) {
	for _, model := range []string{"gpt-6.2-sol", "gpt-6.2-astra"} {
		for _, stream := range []bool{false, true} {
			t.Run(fmt.Sprintf("%s/stream=%t", model, stream), func(t *testing.T) {
				instructions := cacheTransportFixture(t, model)
				response := cacheTransportResponse("resp_http_first", model, "completed")
				reply := cacheTransportReply{body: response}
				if stream {
					response = "data: " + cacheTransportEvent("response.completed", "resp_http_first", model, "completed") + "\n\ndata: [DONE]\n\n"
					reply = cacheTransportReply{body: response, contentType: "text/event-stream"}
				}
				u := newCacheTransportUpstream(t, reply)
				s := New()
				configureCacheTransport(t, s, u, false, true)
				body := cacheTransportBody(t, model, instructions, "", stream, 1)
				st := cacheTransportForward(t, s, body)
				requireCacheTransportResponse(t, st, response, false)
				call := u.snapshot(t, 1)[0]
				requireCacheTransportRewrite(t, call, body, instructions, true)
			})
		}
	}
}

func TestCacheTransportWebSocketFirstTurn(t *testing.T) {
	for _, model := range []string{"gpt-6.2-sol", "gpt-6.2-astra"} {
		t.Run(model, func(t *testing.T) {
			instructions := cacheTransportFixture(t, model)
			event := cacheTransportEvent("response.completed", "resp_ws_first", model, "completed")
			u := newCacheTransportUpstream(t, cacheTransportReply{events: []string{event}})
			s := New()
			configureCacheTransport(t, s, u, true, true)
			body := cacheTransportBody(t, model, instructions, "", true, 1)
			st := cacheTransportForward(t, s, body)
			requireCacheTransportResponse(t, st, "data: "+event+"\n\n", true)
			call := u.snapshot(t, 1)[0]
			requireCacheTransportRewrite(t, call, body, instructions, true)
		})
	}
}

func TestCacheTransportIneligibleRequestsPassThrough(t *testing.T) {
	instructions := cacheTransportFixture(t, "gpt-6.2-sol")
	for _, ws := range []bool{false, true} {
		for _, tc := range []struct {
			name         string
			model        string
			instructions string
			previous     string
			disabled     bool
			compact      bool
		}{
			{name: "custom instructions", model: "gpt-6.2-sol", instructions: "custom instructions\n"},
			{name: "other model", model: "gpt-6.1-sol", instructions: instructions},
			{name: "model suffix", model: "gpt-6.2-sol-2026-11-20", instructions: instructions},
			{name: "disabled", model: "gpt-6.2-sol", instructions: instructions, disabled: true},
			{name: "compact", model: "gpt-6.2-sol", instructions: instructions, compact: true},
			{name: "unknown previous", model: "gpt-6.2-sol", instructions: instructions, previous: "resp_never_seen"},
		} {
			t.Run(fmt.Sprintf("websocket=%t/%s", ws, tc.name), func(t *testing.T) {
				response := cacheTransportResponse("resp_passthrough", tc.model, "completed")
				event := cacheTransportEvent("response.completed", "resp_passthrough", tc.model, "completed")
				actualWS := ws && !tc.compact
				reply := cacheTransportReply{body: response}
				if actualWS {
					reply.events = []string{event}
					response = "data: " + event + "\n\n"
				}
				u := newCacheTransportUpstream(t, reply)
				s := New()
				configureCacheTransport(t, s, u, ws, !tc.disabled)
				body := " \n" + cacheTransportBody(t, tc.model, tc.instructions, tc.previous, ws, 1) + "\n "
				st := cacheTransportRequest(body)
				if tc.compact {
					st.recv[0].GetStart().Url += "/compact"
				}
				if err := s.Forward(st); err != nil {
					t.Fatal(err)
				}
				requireCacheTransportResponse(t, st, response, actualWS)
				call := u.snapshot(t, 1)[0]
				requireCacheTransportUnchanged(t, call, body)
				if tc.compact && call.path != "/backend-api/codex/responses/compact" {
					t.Fatalf("compact request path changed to %q", call.path)
				}
			})
		}
	}
}

func TestCacheTransportCompletedResponseChain(t *testing.T) {
	for _, model := range []string{"gpt-6.2-sol", "gpt-6.2-astra"} {
		for _, mode := range []string{"json", "sse", "websocket"} {
			t.Run(model+"/"+mode, func(t *testing.T) {
				instructions := cacheTransportFixture(t, model)
				var replies []cacheTransportReply
				var responses []string
				for turn := 1; turn <= 3; turn++ {
					id := fmt.Sprintf("resp_chain_%d", turn)
					response := cacheTransportResponse(id, model, "completed")
					reply := cacheTransportReply{body: response}
					if mode != "json" {
						kind := "response.completed"
						if turn == 2 {
							kind = "response.done"
						}
						event := cacheTransportEvent(kind, id, model, "completed")
						reply.events = []string{event}
						response = "data: " + event + "\n\n"
						if mode == "sse" {
							response = ": upstream heartbeat\r\n\r\n" + response + "data: [DONE]\n\n"
							reply.body, reply.contentType = response, "text/event-stream; charset=utf-8"
						}
					}
					replies = append(replies, reply)
					responses = append(responses, response)
				}
				u := newCacheTransportUpstream(t, replies...)
				s := New()
				configureCacheTransport(t, s, u, mode == "websocket", true)
				for turn := 1; turn <= 3; turn++ {
					previous := ""
					if turn > 1 {
						previous = fmt.Sprintf("resp_chain_%d", turn-1)
					}
					body := cacheTransportBody(t, model, instructions, previous, mode != "json", turn)
					st := cacheTransportForward(t, s, body)
					requireCacheTransportResponse(t, st, responses[turn-1], mode == "websocket")
					call := u.snapshot(t, turn)[turn-1]
					requireCacheTransportRewrite(t, call, body, instructions, turn == 1)
				}
			})
		}
	}
}

func TestCacheTransportUnsuccessfulResponsesDoNotRegister(t *testing.T) {
	const model = "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	for _, tc := range []struct {
		name       string
		mode       string
		kind       string
		status     string
		model      string
		omitStatus bool
		truncated  bool
		disconnect bool
		shortBody  bool
		httpStatus int
	}{
		{name: "failed JSON", mode: "json", status: "failed"},
		{name: "incomplete JSON", mode: "json", status: "incomplete"},
		{name: "wrong JSON model", mode: "json", model: "gpt-6.2-astra"},
		{name: "valid JSON followed by read failure", mode: "json", shortBody: true},
		{name: "HTTP failure with completed JSON", mode: "json", httpStatus: http.StatusBadGateway},
		{name: "failed SSE", mode: "sse", kind: "response.failed", status: "failed"},
		{name: "incomplete SSE", mode: "sse", kind: "response.incomplete", status: "incomplete"},
		{name: "done SSE without completed status", mode: "sse", kind: "response.done", omitStatus: true},
		{name: "truncated SSE terminal", mode: "sse", truncated: true},
		{name: "wrong SSE model", mode: "sse", model: "gpt-6.2-astra"},
		{name: "valid SSE followed by read failure", mode: "sse", shortBody: true},
		{name: "failed websocket", mode: "websocket", kind: "response.failed", status: "failed"},
		{name: "incomplete websocket", mode: "websocket", kind: "response.incomplete", status: "incomplete"},
		{name: "done websocket without completed status", mode: "websocket", kind: "response.done", omitStatus: true},
		{name: "wrong websocket model", mode: "websocket", model: "gpt-6.2-astra"},
		{name: "websocket disconnect after created", mode: "websocket", kind: "response.created", status: "in_progress", disconnect: true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			responseModel, status, kind := tc.model, tc.status, tc.kind
			if responseModel == "" {
				responseModel = model
			}
			if status == "" {
				status = "completed"
			}
			if kind == "" {
				kind = "response.completed"
			}
			response := cacheTransportResponse("resp_untrusted", responseModel, status)
			event := cacheTransportEvent(kind, "resp_untrusted", responseModel, status)
			if tc.omitStatus {
				event = strings.Replace(event, `"status":"completed",`, "", 1)
			}
			if tc.truncated {
				event = strings.TrimSuffix(event, "}")
			}
			first := cacheTransportReply{body: response, shortBody: tc.shortBody, status: tc.httpStatus, disconnect: tc.disconnect}
			secondResponse := cacheTransportResponse("resp_probe", model, "completed")
			second := cacheTransportReply{body: secondResponse}
			if tc.mode != "json" {
				response = "data: " + event + "\n\n"
				first.body, first.contentType, first.events = response, "text/event-stream", []string{event}
				nextEvent := cacheTransportEvent("response.completed", "resp_probe", model, "completed")
				secondResponse = "data: " + nextEvent + "\n\n"
				second = cacheTransportReply{body: secondResponse, contentType: "text/event-stream", events: []string{nextEvent}}
			}
			u := newCacheTransportUpstream(t, first, second)
			s := New()
			configureCacheTransport(t, s, u, tc.mode == "websocket", true)
			body := cacheTransportBody(t, model, instructions, "", tc.mode != "json", 1)
			st := cacheTransportForward(t, s, body)
			switch {
			case tc.shortBody:
				requireCacheTransportReadFailure(t, st, response, "PLUGIN_RESPONSE_READ")
			case tc.disconnect:
				requireCacheTransportReadFailure(t, st, response, "PLUGIN_WS_STREAM")
			default:
				wantStatus := tc.httpStatus
				if wantStatus == 0 {
					wantStatus = http.StatusOK
				}
				requireCacheTransportResponse(t, st, response, tc.mode == "websocket", wantStatus)
			}
			requireCacheTransportRewrite(t, u.snapshot(t, 1)[0], body, instructions, true)

			// Probe solely through another real outbound request, not cache state.
			probe := cacheTransportBody(t, model, instructions, "resp_untrusted", tc.mode != "json", 2)
			st = cacheTransportForward(t, s, probe)
			requireCacheTransportResponse(t, st, secondResponse, tc.mode == "websocket")
			requireCacheTransportUnchanged(t, u.snapshot(t, 2)[1], probe)
		})
	}
}

func TestCacheTransportReenableDoesNotTrustOldPrevious(t *testing.T) {
	const model = "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	ids := []string{"resp_before_disable", "resp_while_disabled", "resp_old_probe", "resp_disabled_probe", "resp_fresh"}
	var replies []cacheTransportReply
	for _, id := range ids {
		replies = append(replies, cacheTransportReply{body: cacheTransportResponse(id, model, "completed")})
	}
	u := newCacheTransportUpstream(t, replies...)
	s := New()
	configureCacheTransport(t, s, u, false, true)
	for i, previous := range []string{"", "", "resp_before_disable", "resp_while_disabled", ""} {
		if i == 1 {
			configureCacheTransport(t, s, u, false, false)
		}
		if i == 2 {
			configureCacheTransport(t, s, u, false, true)
		}
		body := cacheTransportBody(t, model, instructions, previous, false, i+1)
		st := cacheTransportForward(t, s, body)
		requireCacheTransportResponse(t, st, replies[i].body, false)
		call := u.snapshot(t, i+1)[i]
		if i == 0 || i == 4 {
			requireCacheTransportRewrite(t, call, body, instructions, true)
		} else {
			requireCacheTransportUnchanged(t, call, body)
		}
	}
}

func TestCacheTransportIdentityIsolation(t *testing.T) {
	const model = "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	for _, tc := range []struct {
		name string
		ws   bool
	}{
		{name: "account"},
		{name: "authorization"},
		{name: "body thread", ws: true},
		{name: "prompt cache key", ws: true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			var replies []cacheTransportReply
			var responses []string
			for i := 0; i < 3; i++ {
				id := fmt.Sprintf("resp_scoped_%d", i)
				response := cacheTransportResponse(id, model, "completed")
				reply := cacheTransportReply{body: response}
				if tc.ws {
					event := cacheTransportEvent("response.completed", id, model, "completed")
					reply.events = []string{event}
					response = "data: " + event + "\n\n"
				}
				replies = append(replies, reply)
				responses = append(responses, response)
			}
			u := newCacheTransportUpstream(t, replies...)
			s := New()
			configureCacheTransport(t, s, u, tc.ws, true)
			for turn := 0; turn < 3; turn++ {
				previous := ""
				if turn > 0 {
					previous = "resp_scoped_0"
				}
				body := cacheTransportBody(t, model, instructions, previous, tc.ws, turn+1)
				thread, cacheKey := "thread-A", "cache-A"
				if turn == 1 && tc.name == "body thread" {
					thread = "thread-B"
				}
				if turn == 1 && tc.name == "prompt cache key" {
					cacheKey = "cache-B"
				}
				body = cacheTransportWithFields(t, body, map[string]any{
					"client_metadata": map[string]any{"thread_id": thread}, "prompt_cache_key": cacheKey,
				})
				st := cacheTransportRequest(body)
				start := st.recv[0].GetStart()
				if turn == 1 && tc.name == "account" {
					start.AccountId++
				}
				if turn == 1 && tc.name == "authorization" {
					start.Headers["Authorization"] = &pluginv1.HeaderValues{Values: []string{"Bearer rotated-token"}}
				}
				if err := s.Forward(st); err != nil {
					t.Fatal(err)
				}
				requireCacheTransportResponse(t, st, responses[turn], tc.ws)
				call := u.snapshot(t, turn+1)[turn]
				if turn == 1 {
					requireCacheTransportUnchanged(t, call, body)
				} else {
					// The original scope remains usable after the foreign probe.
					requireCacheTransportRewrite(t, call, body, instructions, turn == 0)
				}
			}
		})
	}
}

func TestCacheTransportWebSocketFallbackRewritesHTTPWithoutCreateEnvelope(t *testing.T) {
	const model = "gpt-6.2-astra"
	instructions := cacheTransportFixture(t, model)
	completed := cacheTransportEvent("response.completed", "resp_fallback", model, "completed")
	fallback := "data: " + completed + "\n\ndata: [DONE]\n\n"
	continued := cacheTransportEvent("response.done", "resp_after_fallback", model, "completed")
	u := newCacheTransportUpstream(t,
		cacheTransportReply{disconnect: true},
		cacheTransportReply{body: fallback, contentType: "text/event-stream"},
		cacheTransportReply{events: []string{continued}},
	)
	s := New()
	configureCacheTransport(t, s, u, true, true)
	body := cacheTransportBody(t, model, instructions, "", true, 1)
	st := cacheTransportForward(t, s, body)
	requireCacheTransportResponse(t, st, fallback, false)
	calls := u.snapshot(t, 2)
	if calls[0].transport != "websocket" || calls[1].transport != "http" {
		t.Fatalf("want WS send followed by HTTP fallback, got %s then %s", calls[0].transport, calls[1].transport)
	}
	for _, call := range calls {
		requireCacheTransportRewrite(t, call, body, instructions, true)
	}

	// Completion on the fallback HTTP route may establish the next WS delta.
	delta := cacheTransportBody(t, model, instructions, "resp_fallback", true, 2)
	st = cacheTransportForward(t, s, delta)
	requireCacheTransportResponse(t, st, "data: "+continued+"\n\n", true)
	requireCacheTransportRewrite(t, u.snapshot(t, 3)[2], delta, instructions, false)
}
