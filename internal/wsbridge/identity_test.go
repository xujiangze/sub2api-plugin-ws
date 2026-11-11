package wsbridge

import (
	"net/http"
	"testing"
)

func TestConnectionKeySessionAliasesRemainIndependent(t *testing.T) {
	for _, names := range [][2]string{{"Session-Id", "session_id"}, {"Conversation-Id", "conversation_id"}} {
		t.Run(names[0], func(t *testing.T) {
			header := make(http.Header)
			header.Set(names[0], "parent")
			header.Set(names[1], "child-A")
			first := connectionKey("wss://example/responses", "direct", 8, header, RequestScope{})
			header.Set(names[1], "child-B")
			if first == connectionKey("wss://example/responses", "direct", 8, header, RequestScope{}) {
				t.Fatal("hyphenated parent header hid underscore child identity")
			}
			header.Set(names[1], "child-A")
			header.Set(names[0], "other-parent")
			if first == connectionKey("wss://example/responses", "direct", 8, header, RequestScope{}) {
				t.Fatal("underscore child header hid hyphenated parent identity")
			}
		})
	}
}

func TestConnectionKeyScopesAndHeaderValues(t *testing.T) {
	header := make(http.Header)
	header.Add("session_id", "first")
	header.Add("session_id", "second")
	base := connectionKey("wss://example/responses", "direct", 8, header, NewRequestScope(RequestIdentity{PromptCacheKey: "child-A"}))
	header.Set("session_id", "first")
	header.Add("session_id", "third")
	if base == connectionKey("wss://example/responses", "direct", 8, header, NewRequestScope(RequestIdentity{PromptCacheKey: "child-A"})) {
		t.Fatal("different handshake values shared a connection key")
	}
	header.Set("session_id", "first")
	header.Add("session_id", "second")
	if base == connectionKey("wss://example/responses", "direct", 8, header, NewRequestScope(RequestIdentity{PromptCacheKey: "child-B"})) {
		t.Fatal("different child scopes shared a connection key")
	}
	if base == connectionKey("wss://example/responses", "direct", 43, header, NewRequestScope(RequestIdentity{PromptCacheKey: "child-A"})) {
		t.Fatal("different accounts shared a connection key")
	}
}
