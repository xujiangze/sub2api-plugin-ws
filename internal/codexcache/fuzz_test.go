package codexcache_test

import (
	"bytes"
	"encoding/json"
	"os"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
)

func FuzzPrepare(f *testing.F) {
	for _, model := range []string{"gpt-6.2-sol", "gpt-6.2-astra"} {
		fixture, err := os.ReadFile("testdata/" + model + ".txt")
		if err != nil {
			f.Fatal(err)
		}
		seed, _ := json.Marshal(map[string]any{"model": model, "instructions": string(fixture), "input": []any{map[string]any{"role": "user", "content": "hello"}}})
		f.Add(seed)
		if model == "gpt-6.2-sol" {
			f.Add(bytes.Replace(seed, []byte(`"model":"gpt-6.2-sol"`), []byte(`"model":"gpt-6.2-s\u006fl"`), 1))
		}
	}
	f.Add([]byte(`{"model":"gpt-6.1-sol","input":[]}`))
	f.Add([]byte(`null`))
	f.Fuzz(func(t *testing.T, body []byte) {
		original := bytes.Clone(body)
		cache := codexcache.New(codexcache.Options{})
		rewritten, pending := cache.Prepare(body, codexcache.Identity{})
		if !bytes.Equal(body, original) {
			t.Fatal("Prepare modified the caller's request buffer")
		}
		if pending == nil {
			if !bytes.Equal(body, rewritten) {
				t.Fatal("skipped request was not preserved byte for byte")
			}
			return
		}
		if !json.Valid(rewritten) {
			t.Fatal("rewritten request is not valid JSON")
		}
		var fields map[string]json.RawMessage
		_ = json.Unmarshal(rewritten, &fields)
		var model string
		if err := json.Unmarshal(fields["model"], &model); err != nil || (model != "gpt-6.2-sol" && model != "gpt-6.2-astra") {
			t.Fatal("non-target model was rewritten")
		}
		if string(fields["instructions"]) != `""` {
			t.Fatal("rewritten default still exists at the top level")
		}
		again, _ := cache.Prepare(rewritten, codexcache.Identity{})
		if !bytes.Equal(again, rewritten) {
			t.Fatal("rewrite is not idempotent")
		}
	})
}

func FuzzObserverChunking(f *testing.F) {
	f.Add([]byte("data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_1\",\"status\":\"completed\"}}\n\n"), uint8(7))
	f.Add([]byte("data: [DONE]\r\n\r\n"), uint8(1))
	f.Fuzz(func(t *testing.T, body []byte, size uint8) {
		whole := codexcache.NewObserver("text/event-stream", "gpt-6.2-sol")
		whole.Write(body)
		chunked := codexcache.NewObserver("text/event-stream", "gpt-6.2-sol")
		step := int(size) + 1
		for remaining := body; len(remaining) > 0; {
			n := min(step, len(remaining))
			chunked.Write(remaining[:n])
			remaining = remaining[n:]
		}
		if whole.CompletedID() != chunked.CompletedID() {
			t.Fatal("completion depends on transport chunk boundaries")
		}
	})
}
