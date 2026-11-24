package pluginserver

import (
	"encoding/base64"
	"fmt"
	"net/http"
	"testing"
	"time"
)

func plusTestToken(plan, account string) string {
	payload := fmt.Sprintf(`{"exp":%d,"https://api.openai.com/auth":{"chatgpt_plan_type":%q,"chatgpt_account_id":%q}}`, time.Now().Add(time.Hour).Unix(), plan, account)
	return "eyJhbGciOiJSUzI1NiJ9." + base64.RawURLEncoding.EncodeToString([]byte(payload)) + ".c2lnbmF0dXJl"
}

func TestPlusSessionIdentitySeparatesThreadsAndIgnoresTurnIDs(t *testing.T) {
	h := http.Header{"Session_id": {"account-wide"}, "X-Codex-Turn-Metadata": {`{"thread_id":"parent","turn_id":"turn-1"}`}}
	a, _ := plusSessionIdentity(h, []byte(`{"client_metadata":{"thread_id":"child-a"},"prompt_cache_key":"cache-a"}`))
	b, _ := plusSessionIdentity(h, []byte(`{"client_metadata":{"thread_id":"child-b"},"prompt_cache_key":"cache-a"}`))
	if a == "" || b == "" || a == b {
		t.Fatal("distinct body child threads must not be hidden by a shared parent/session")
	}
	h.Set("X-Codex-Turn-Metadata", `{"thread_id":"parent","turn_id":"turn-2"}`)
	a2, prev := plusSessionIdentity(h, []byte(`{"client_metadata":{"thread_id":"child-a"},"prompt_cache_key":"cache-b","previous_response_id":" resp_a "}`))
	if a != a2 || prev != "resp_a" {
		t.Fatalf("turn/cache change must preserve thread binding: same=%v prev=%q", a == a2, prev)
	}
	x, _ := plusSessionIdentity(http.Header{"Session_id": {"session-a"}}, nil)
	y, _ := plusSessionIdentity(http.Header{"Session_id": {"session-b"}}, nil)
	if x == "" || y == "" || x == y {
		t.Fatal("session_id must distinguish sessions when no thread exists")
	}
	if key, _ := plusSessionIdentity(nil, []byte(`{"model":"gpt-5","stream":true}`)); key != "" {
		t.Fatal("requests without a stable selector must not share an invented identity")
	}
}

func TestPlusSessionIdentityUsesTheFirstStableSelector(t *testing.T) {
	base, _ := plusSessionIdentity(http.Header{"Session_id": {"account-wide"}}, []byte(`{"client_metadata":{"thread_id":"thread-1"}}`))
	for name, header := range map[string]http.Header{
		"extra thread header":  {"Session_id": {"account-wide"}, "Thread-Id": {"thread-1"}},
		"no session header":    {},
		"other session header": {"Session_id": {"another-session"}, "X-Session-Id": {"x"}},
	} {
		if key, _ := plusSessionIdentity(header, []byte(`{"client_metadata":{"thread_id":"thread-1"},"prompt_cache_key":"cache"}`)); key != base {
			t.Fatalf("%s: extra or missing lower-priority fields changed the session key", name)
		}
	}
	// The same thread carried only by the header thread keeps the same key.
	if key, _ := plusSessionIdentity(http.Header{"Thread-Id": {"thread-1"}}, nil); key != base {
		t.Fatal("the same thread ID from another field produced a different key")
	}
	session, _ := plusSessionIdentity(http.Header{"Session_id": {"account-wide"}}, nil)
	if session == base {
		t.Fatal("a thread selector must take precedence over the session ID")
	}
}

func TestPlusEligibilityUsesEffectiveOAuthIdentity(t *testing.T) {
	for _, plan := range []string{"plus", "pro", "team", "business", "enterprise", "free", "", "plus_pro", "PLUS"} {
		t.Run(plan, func(t *testing.T) {
			h := http.Header{"Authorization": {"Bearer " + plusTestToken(plan, "personal")}, "Chatgpt-Account-Id": {"personal"}}
			if got := isPlusOAuth(h); got != (plan == "plus") {
				t.Fatalf("plan %q: Plus eligibility=%v", plan, got)
			}
		})
	}
	h := http.Header{"Authorization": {"Bearer " + plusTestToken("plus", "personal")}, "Chatgpt-Account-Id": {"workspace"}}
	if isPlusOAuth(h) {
		t.Fatal("a Plus personal token must not enable pooling for another workspace")
	}
	h.Set("Chatgpt-Account-Id", "personal")
	h.Add("Authorization", "Bearer "+plusTestToken("pro", "personal"))
	if isPlusOAuth(h) {
		t.Fatal("ambiguous authorization must not enable pooling")
	}
	for _, payload := range []string{
		`{"exp":1,"https://api.openai.com/auth":{"chatgpt_plan_type":"plus"}}`,
		`{"https://api.openai.com/auth":{"chatgpt_plan_type":"pro","chatgpt_plan_type":"plus"}}`,
		`{"https://api.openai.com/auth":{"chatgpt_plan_type":"plus"},"https://api.openai.com/auth":{"chatgpt_plan_type":"pro"}}`,
		`null`,
	} {
		h := http.Header{"Authorization": {"Bearer eyJhbGciOiJSUzI1NiJ9." + base64.RawURLEncoding.EncodeToString([]byte(payload)) + ".c2ln"}}
		if isPlusOAuth(h) {
			t.Fatalf("ambiguous/expired/invalid claims must not enable pooling: %s", payload)
		}
	}
}
