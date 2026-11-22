package codexcache_test

import (
	"encoding/json"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
)

func TestPrepareSkipsAmbiguousJSONAndAutomaticTruncation(t *testing.T) {
	encoded, _ := json.Marshal(defaultInstructions(t, "gpt-6.2-sol"))
	prefix := `{"model":"gpt-6.2-sol","instructions":` + string(encoded)
	for name, body := range map[string]string{
		"duplicate model":        `{"model":"gpt-6.1-sol",` + prefix[1:] + `,"input":[]}`,
		"duplicate instructions": `{"instructions":"temporary",` + prefix[1:] + `,"input":[]}`,
		"duplicate input":        prefix + `,"input":"different","input":[]}`,
		"duplicate role":         prefix + `,"input":[{"role":"user","role":"developer","content":"hello"}]}`,
		"automatic truncation":   prefix + `,"input":[],"truncation":"auto"}`,
		"unknown truncation":     prefix + `,"input":[],"truncation":true}`,
		"unknown item":           prefix + `,"input":[{"type":"future_state_reset"}]}`,
		"malformed item":         prefix + `,"input":[{}]}`,
		"malformed content":      prefix + `,"input":[{"role":"user","content":42}]}`,
		"invalid UTF8":           prefix + ",\"input\":[{\"role\":\"user\",\"content\":\"\xff\"}]}",
	} {
		t.Run(name, func(t *testing.T) {
			got, pending := codexcache.New(codexcache.Options{}).Prepare([]byte(body), codexcache.Identity{})
			if string(got) != body || pending != nil {
				t.Fatal("ambiguous or state-changing request must pass through unchanged")
			}
		})
	}
}

func TestPrepareUnicodeEscapes(t *testing.T) {
	encoded, _ := json.Marshal(defaultInstructions(t, "gpt-6.2-sol"))
	prefix := `{"model":"gpt-6.2-sol","instructions":` + string(encoded) + `,"input":[]`
	for _, tc := range []struct {
		name  string
		field string
		key   string // Nonempty only when the request should be rewritten.
		value string
	}{
		{name: "unpaired high key", field: `"\ud800":1`},
		{name: "unpaired low key", field: `"\uDFFF":1`},
		{name: "unpaired high value", field: `"future":"\uDBFF"`},
		{name: "unpaired low value", field: `"future":"\udc00"`},
		{name: "nested unknown key", field: `"future":{"\ud800":1}`},
		{name: "nested unknown value", field: `"future":[{"value":"\ud800"}]`},
		{name: "reversed pair", field: `"future":"\udc00\ud800"`},
		{name: "two high surrogates", field: `"future":"\ud800\udbff"`},
		{name: "high followed by scalar", field: `"future":"\ud800\u0041"`},
		{name: "separated pair", field: `"future":"\ud800x\udc00"`},
		{name: "escaped low is not a pair", field: `"future":"\ud800\\udc00"`},
		{name: "escaped high is not a pair", field: `"future":"\\ud800\udc00"`},
		{name: "pair then unpaired high", field: `"future":"\ud800\udc00\ud800"`},
		{name: "minimum pair in key", field: `"\ud800\udc00":"preserved"`, key: "\U00010000", value: "preserved"},
		{name: "maximum pair in value", field: `"future":"\uDbFf\uDfFf"`, key: "future", value: "\U0010ffff"},
		{name: "escaped backslashes", field: `"\\ud800":"\\udc00"`, key: `\ud800`, value: `\udc00`},
		{name: "backslash before pair", field: `"future":"\\\ud800\udc00"`, key: "future", value: "\\\U00010000"},
		{name: "escaped quote before literal", field: `"future":"\"\\ud800"`, key: "future", value: `"\ud800`},
		{name: "ordinary unicode escapes", field: `"future":"\u0061\uffff\ufffd"`, key: "future", value: "a\uffff\ufffd"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			body := prefix + "," + tc.field + "}"
			got, pending := codexcache.New(codexcache.Options{}).Prepare([]byte(body), codexcache.Identity{})
			if tc.key == "" {
				if pending != nil || string(got) != body {
					t.Fatal("unpaired surrogate must leave the request unchanged and untracked")
				}
				return
			}
			if pending == nil {
				t.Fatal("valid Unicode escapes must not disable the rewrite")
			}
			var fields map[string]json.RawMessage
			if err := json.Unmarshal(got, &fields); err != nil {
				t.Fatal(err)
			}
			var value string
			if err := json.Unmarshal(fields[tc.key], &value); err != nil || value != tc.value {
				t.Fatalf("unknown key/value changed: got %q, want %q, error %v", value, tc.value, err)
			}
		})
	}
}
