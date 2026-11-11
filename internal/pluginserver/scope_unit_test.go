package pluginserver

import (
	"bytes"
	"net/http"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
)

func TestWebSocketRequestScopeStableMetadata(t *testing.T) {
	header := make(http.Header)
	header.Set("X-Codex-Turn-Metadata", `{"thread_id":"child","turn_id":1}`)
	first := []byte(`{"model":"gpt-6.1-sol","prompt_cache_key":"cache","client_metadata":{"thread_id":"child","x-codex-turn-metadata":"{\"thread_id\":\"child\",\"turn_id\":1}"},"input":["first"]}`)
	second := []byte(`{"input":["different history"],"client_metadata":{"x-codex-turn-metadata":{"turn_id":2,"thread_id":"child"},"thread_id":"child","request_id":"new"},"prompt_cache_key":"cache","model":"gpt-6.1-sol"}`)
	before := bytes.Clone(first)
	want := webSocketRequestScope(header, first)
	header.Set("X-Codex-Turn-Metadata", `{"trace_id":"new","turn_id":2,"thread_id":"child"}`)
	if got := webSocketRequestScope(header, second); got != want {
		t.Fatalf("turn ID, input history, JSON key order or metadata representation changed scope:\n%v\n%v", want, got)
	}
	if !bytes.Equal(first, before) {
		t.Fatal("scope extraction modified the payload")
	}
}

func TestWebSocketRequestScopeIgnoresInvalidOptionalFields(t *testing.T) {
	for _, input := range []string{
		`{}`,
		`{"model":3,"prompt_cache_key":false,"client_metadata":null}`,
		`{"client_metadata":{"thread_id":7,"x-codex-turn-metadata":"{invalid"}}`,
		`{"client_metadata":{"thread_id":"  ","x-codex-turn-metadata":{"thread_id":[]}}}`,
	} {
		header := make(http.Header)
		header.Set("X-Codex-Turn-Metadata", "{invalid")
		if got := webSocketRequestScope(header, []byte(input)); got != (wsbridge.RequestScope{}) {
			t.Errorf("invalid optional identity must be ignored: %s -> %v", input, got)
		}
	}
	header := make(http.Header)
	header.Set("X-Codex-Turn-Metadata", `{"thread_id":"child"}`)
	if got := webSocketRequestScope(header, []byte(`{"client_metadata":7}`)); got != wsbridge.NewRequestScope(wsbridge.RequestIdentity{HeaderThread: "child"}) {
		t.Fatalf("invalid body metadata hid valid header identity: %v", got)
	}
}

func TestWebSocketRequestScopeKeepsSourcesSeparate(t *testing.T) {
	header := make(http.Header)
	header.Set("X-Codex-Turn-Metadata", `{"thread_id":"parent"}`)
	payload := []byte(`{"prompt_cache_key":"cache","client_metadata":{"thread_id":"child","x-codex-turn-metadata":{"thread_id":"embedded"}}}`)
	want := wsbridge.NewRequestScope(wsbridge.RequestIdentity{
		HeaderThread: "parent", BodyThread: "child", EmbeddedThread: "embedded", PromptCacheKey: "cache",
	})
	if got := webSocketRequestScope(header, payload); got != want {
		t.Fatalf("thread sources were collapsed: got=%v want=%v", got, want)
	}
}
