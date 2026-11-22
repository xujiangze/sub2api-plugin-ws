package pluginserver

import (
	"strings"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
)

func TestCacheWSDocumentObservationIsBoundedBeforeSplitting(t *testing.T) {
	doc := []byte("{" + strings.Repeat("\n", 2<<20) + `"type":"response.completed","response":{"id":"resp_large","status":"completed"}}`)
	observer := codexcache.NewObserver("text/event-stream")
	observeWSDocument(observer, doc)
	if observer.CompletedID() != "" {
		t.Fatal("oversized event must not create response-chain proof")
	}
	result := testing.Benchmark(func(b *testing.B) {
		for range b.N {
			observeWSDocument(codexcache.NewObserver("text/event-stream"), doc)
		}
	})
	if result.AllocedBytesPerOp() > 8<<20 {
		t.Fatalf("WS observation allocates with the newline count: %d bytes/op", result.AllocedBytesPerOp())
	}
}
