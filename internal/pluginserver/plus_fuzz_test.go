package pluginserver

import (
	"net/http"
	"testing"
)

func FuzzPlusRoutingIdentity(f *testing.F) {
	f.Add(`{"client_metadata":{"thread_id":"child"},"previous_response_id":"resp_1"}`, "Bearer "+plusTestToken("plus", "personal"))
	f.Add(`{"client_metadata":{"thread_id":1},"session_id":null}`, "Bearer not-a-jwt")
	f.Add(`{"x":null,"x":1}`, "")
	f.Fuzz(func(t *testing.T, body, authorization string) {
		if len(body) > 1<<20 || len(authorization) > 1<<20 {
			t.Skip()
		}
		h := http.Header{"Authorization": {authorization}, "Session_id": {"stable"}}
		_, _ = plusSessionIdentity(h, []byte(body))
		_ = isPlusOAuth(h)
	})
}
