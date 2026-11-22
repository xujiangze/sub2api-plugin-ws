package pluginserver

import (
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"sync"
	"testing"
	"time"
)

func configureCacheRoute(t *testing.T, s *Server, proxyURL string, ws bool) {
	t.Helper()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":%t,"gpt62_cache_default_instructions":true,"http_fallback_before_first_event":false,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":%q,"dial_timeout_seconds":2,"first_event_timeout_seconds":2,"event_read_timeout_seconds":2}`, ws, proxyURL))
}

func TestCacheRouteHTTPSameURL303DoesNotRegister(t *testing.T) {
	const model = "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	response := cacheTransportResponse("resp_303_get", model, "completed")
	var mu sync.Mutex
	var calls []cacheTransportCall
	var methods, urls []string
	proxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		body, err := io.ReadAll(r.Body)
		if err != nil {
			t.Error(err)
			return
		}
		mu.Lock()
		calls = append(calls, cacheTransportCall{transport: "http", body: body, contentLength: r.ContentLength, header: r.Header.Clone()})
		methods, urls = append(methods, r.Method), append(urls, r.URL.String())
		n := len(calls)
		mu.Unlock()
		if n == 1 {
			w.Header().Set("Location", cacheTransportURL)
			w.WriteHeader(http.StatusSeeOther)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = io.WriteString(w, response)
	}))
	t.Cleanup(proxy.Close)
	s := New()
	configureCacheRoute(t, s, proxy.URL, false)
	body := cacheTransportBody(t, model, instructions, "", false, 1)
	requireCacheTransportResponse(t, cacheTransportForward(t, s, body), response, false)
	probe := cacheTransportBody(t, model, instructions, "resp_303_get", false, 2)
	requireCacheTransportResponse(t, cacheTransportForward(t, s, probe), response, false)

	mu.Lock()
	defer mu.Unlock()
	if !reflect.DeepEqual(methods, []string{"POST", "GET", "POST"}) || !reflect.DeepEqual(urls, []string{cacheTransportURL, cacheTransportURL, cacheTransportURL}) {
		t.Fatalf("want POST -> same-URL GET, then independent POST probe; methods=%v URLs=%v", methods, urls)
	}
	if len(calls[1].body) != 0 {
		t.Fatal("303 GET must not carry the rewritten POST body")
	}
	requireCacheTransportRewrite(t, calls[0], body, instructions, true)
	requireCacheTransportUnchanged(t, calls[2], probe)
}

func TestCacheRouteWebSocketRedirectAndReuseNeverRewriteOrRegister(t *testing.T) {
	const model = "gpt-6.2-sol"
	instructions := cacheTransportFixture(t, model)
	ids := []string{"resp_redirect_first", "resp_redirect_reused"}
	var replies []cacheTransportReply
	for _, id := range ids {
		replies = append(replies, cacheTransportReply{events: []string{cacheTransportEvent("response.completed", id, model, "completed")}})
	}
	for _, id := range ids {
		replies = append(replies, cacheTransportReply{body: cacheTransportResponse("resp_probe_"+id, model, "completed")})
	}
	u := newCacheTransportUpstream(t, replies...)
	var mu sync.Mutex
	var handshakes []string
	proxy := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if strings.EqualFold(r.Header.Get("Upgrade"), "websocket") {
			mu.Lock()
			handshakes = append(handshakes, r.URL.Host)
			mu.Unlock()
			if r.URL.Host == "upstream.example" {
				w.Header().Set("Location", "http://redirected.example/backend-api/codex/responses")
				w.WriteHeader(http.StatusTemporaryRedirect)
				return
			}
		}
		u.serveHTTP(w, r)
	}))
	t.Cleanup(proxy.Close)
	s := New()
	configureCacheRoute(t, s, proxy.URL, true)

	for i, id := range ids {
		// Use a fresh turn on the reused connection too: an unknown previous
		// would otherwise hide a missing redirected-connection guard.
		body := cacheTransportBody(t, model, instructions, "", true, i+1)
		requireCacheTransportResponse(t, cacheTransportForward(t, s, body), "data: "+cacheTransportEvent("response.completed", id, model, "completed")+"\n\n", true)
		requireCacheTransportUnchanged(t, u.snapshot(t, i+1)[i], body)
	}
	mu.Lock()
	gotHandshakes := append([]string(nil), handshakes...)
	mu.Unlock()
	if !reflect.DeepEqual(gotHandshakes, []string{"upstream.example", "redirected.example"}) {
		t.Fatalf("want one A -> B handshake and connection reuse, got %v", gotHandshakes)
	}
	u.mu.Lock()
	connections := len(u.conns)
	u.mu.Unlock()
	if connections != 1 {
		t.Fatalf("expected reused redirected connection, got %d connections", connections)
	}

	// A separate, nonredirected HTTP route exposes any accidental cache
	// registration, even if the redirected WS guard hides it during reuse.
	for i, id := range ids {
		probe := cacheTransportBody(t, model, instructions, id, false, i+3)
		requireCacheTransportResponse(t, cacheTransportForward(t, s, probe), replies[i+2].body, false)
		requireCacheTransportUnchanged(t, u.snapshot(t, i+3)[i+2], probe)
	}
}

func TestCacheRouteHTTPHostDoesNotAuthorizeDifferentWebSocketHost(t *testing.T) {
	const model = "gpt-6.2-sol"
	const customHost = "virtual-host.example"
	instructions := cacheTransportFixture(t, model)
	response := cacheTransportResponse("resp_virtual_host", model, "completed")
	event := cacheTransportEvent("response.completed", "resp_url_host", model, "completed")
	u := newCacheTransportUpstream(t,
		cacheTransportReply{body: response},
		cacheTransportReply{events: []string{event}},
		cacheTransportReply{body: cacheTransportResponse("resp_same_virtual_host", model, "completed")},
	)
	s := New()
	configureCacheRoute(t, s, u.srv.URL, true)
	for turn := 0; turn < 3; turn++ {
		previous := ""
		if turn != 0 {
			previous = "resp_virtual_host"
		}
		ws := turn == 1
		body := cacheTransportBody(t, model, instructions, previous, ws, turn+1)
		st := cacheTransportRequest(body)
		st.recv[0].GetStart().Host = customHost // Same Start.Host in both protocols.
		if err := s.Forward(st); err != nil {
			t.Fatal(err)
		}
		want := response
		if ws {
			want = "data: " + event + "\n\n"
		} else if turn == 2 {
			want = cacheTransportResponse("resp_same_virtual_host", model, "completed")
		}
		requireCacheTransportResponse(t, st, want, ws)
		call := u.snapshot(t, turn+1)[turn]
		if ws {
			if call.host != "upstream.example" {
				t.Fatalf("WS handshake Host=%q, want logical URL host", call.host)
			}
			requireCacheTransportUnchanged(t, call, body)
		} else {
			if call.host != customHost {
				t.Fatalf("HTTP wire Host=%q, want %q", call.host, customHost)
			}
			requireCacheTransportRewrite(t, call, body, instructions, turn == 0)
		}
	}
}

func TestCacheRouteInFlightProxyChangeRecordsOnlyActualEgress(t *testing.T) {
	const model = "gpt-6.2-astra"
	instructions := cacheTransportFixture(t, model)
	for _, ws := range []bool{false, true} {
		t.Run(fmt.Sprintf("websocket=%t", ws), func(t *testing.T) {
			reply := func(id string) (cacheTransportReply, string) {
				response := cacheTransportResponse(id, model, "completed")
				r := cacheTransportReply{body: response}
				if ws {
					event := cacheTransportEvent("response.completed", id, model, "completed")
					r.events = []string{event}
					response = "data: " + event + "\n\n"
				}
				return r, response
			}
			firstReply, firstResponse := reply("resp_actual_proxy_b")
			aReply, aResponse := reply("resp_proxy_a_probe")
			bReply, bResponse := reply("resp_proxy_b_continuation")
			a := newCacheTransportUpstream(t, aReply)
			b := newCacheTransportUpstream(t, firstReply, bReply)
			s := New()
			configureCacheRoute(t, s, a.srv.URL, ws)
			body := cacheTransportBody(t, model, instructions, "", ws, 1)
			st := &gatedCacheStream{
				scriptedStream: cacheTransportRequest(body),
				started:        make(chan struct{}), resume: make(chan struct{}),
			}
			var once sync.Once
			resume := func() { once.Do(func() { close(st.resume) }) }
			t.Cleanup(resume)
			finished := make(chan error, 1)
			go func() { finished <- s.Forward(st) }()
			select {
			case <-st.started:
			case <-time.After(5 * time.Second):
				t.Fatal("request did not reach the post-config-snapshot body gate")
			}
			configureCacheRoute(t, s, b.srv.URL, ws)
			resume()
			select {
			case err := <-finished:
				if err != nil {
					t.Fatal(err)
				}
			case <-time.After(5 * time.Second):
				t.Fatal("forward did not finish after releasing the request body")
			}
			requireCacheTransportResponse(t, st.scriptedStream, firstResponse, ws)
			a.snapshot(t, 0) // Old cfg A was captured, but actual egress was B.
			requireCacheTransportRewrite(t, b.snapshot(t, 1)[0], body, instructions, true)

			configureCacheRoute(t, s, a.srv.URL, ws)
			aProbe := cacheTransportBody(t, model, instructions, "resp_actual_proxy_b", ws, 2)
			requireCacheTransportResponse(t, cacheTransportForward(t, s, aProbe), aResponse, ws)
			requireCacheTransportUnchanged(t, a.snapshot(t, 1)[0], aProbe)

			configureCacheRoute(t, s, b.srv.URL, ws)
			bProbe := cacheTransportBody(t, model, instructions, "resp_actual_proxy_b", ws, 3)
			requireCacheTransportResponse(t, cacheTransportForward(t, s, bProbe), bResponse, ws)
			requireCacheTransportRewrite(t, b.snapshot(t, 2)[1], bProbe, instructions, false)
		})
	}
}
