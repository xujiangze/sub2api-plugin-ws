package pluginserver

import (
	"net/http"
	"testing"
)

func TestHTTPResponseStartStripsPluginWSMetadata(t *testing.T) {
	headers := make(http.Header)
	headers.Set("X-Sub2api-Upstream-Transport", "websocket-v2")
	headers.Set("X-Sub2api-Plugin-Preflight-Sse", "1")
	headers.Set("X-Request-Id", "http-request")
	start := responseStart(&http.Response{StatusCode: http.StatusOK, Header: headers})
	got := headersFromProto(start.Headers)
	if got.Get("X-Sub2api-Upstream-Transport") != "" || got.Get("X-Sub2api-Plugin-Preflight-Sse") != "" {
		t.Fatal("HTTP passthrough or fallback must not advertise plugin WS")
	}
	if got.Get("X-Request-Id") != "http-request" {
		t.Fatal("ordinary upstream headers must be preserved")
	}
	if headers.Get("X-Sub2api-Upstream-Transport") != "websocket-v2" {
		t.Fatal("response header filtering must not mutate the upstream response")
	}
}
