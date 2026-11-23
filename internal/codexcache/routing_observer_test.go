package codexcache

import "testing"

func TestResponseObserverKeepsRoutingIdentityAcrossCompaction(t *testing.T) {
	response := `{"id":"resp_compacted","object":"response","status":"completed","output":[{"type":"compaction","encrypted_content":"opaque"}]}`
	for _, tc := range []struct{ contentType, body string }{
		{"application/json", response},
		{"text/event-stream", "data: {\"type\":\"response.completed\",\"response\":" + response + "}\n\n"},
	} {
		t.Run(tc.contentType, func(t *testing.T) {
			routing := NewResponseObserver(tc.contentType)
			cache := NewObserver(tc.contentType)
			for _, b := range []byte(tc.body) {
				routing.Write([]byte{b})
				cache.Write([]byte{b})
			}
			if got := routing.CompletedID(); got != "resp_compacted" {
				t.Fatalf("successful compaction must retain egress alias: %q", got)
			}
			if got := cache.CompletedID(); got != "" {
				t.Fatalf("compaction must still invalidate instruction-cache proof: %q", got)
			}
		})
	}
	for _, body := range []string{
		`{"id":"resp_failed","status":"failed","output":[{"type":"compaction"}]}`,
		`{"id":"resp_error","status":"completed","error":{"message":"failed"}}`,
		`{"id":"a","id":"b","status":"completed"}`,
	} {
		routing := NewResponseObserver("application/json")
		routing.Write([]byte(body))
		if got := routing.CompletedID(); got != "" {
			t.Fatalf("routing must not trust invalid completion: %q", got)
		}
	}
}
