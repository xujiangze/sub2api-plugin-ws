package codexcache_test

import (
	"encoding/json"
	"os"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
)

func defaultInstructions(t *testing.T, model string) string {
	t.Helper()
	body, err := os.ReadFile("testdata/" + model + ".txt")
	if err != nil {
		t.Fatal(err)
	}
	return string(body)
}

func requestBody(t *testing.T, fields map[string]any) []byte {
	t.Helper()
	body, err := json.Marshal(fields)
	if err != nil {
		t.Fatal(err)
	}
	return body
}

func TestPrepareSkipsEveryOtherModelAndUnknownInstructions(t *testing.T) {
	instructions := defaultInstructions(t, "gpt-6.2-sol")
	models := []any{"gpt-6.1-sol", "gpt-6.2", "gpt-6.2-sol-high", "gpt-6.2-astra-2026-11-18", "openai/gpt-6.2-sol", "GPT-6.2-SOL", " gpt-6.2-sol", "gpt-6.2-sol ", nil, 62}
	for _, model := range models {
		body := requestBody(t, map[string]any{"model": model, "instructions": instructions, "input": []any{}})
		got, pending := codexcache.New(codexcache.Options{}).Prepare(body, codexcache.Identity{})
		if string(got) != string(body) || pending != nil {
			t.Fatalf("non-exact model %v was changed", model)
		}
	}
	for _, text := range []string{"", " ", "this turn only", instructions + "\n", "custom system\n\n" + instructions, instructions + "\n\nextra", defaultInstructions(t, "gpt-6.2-astra")} {
		body := requestBody(t, map[string]any{"model": "gpt-6.2-sol", "instructions": text, "input": []any{}})
		got, pending := codexcache.New(codexcache.Options{}).Prepare(body, codexcache.Identity{})
		if string(got) != string(body) || pending != nil {
			t.Fatal("unknown, mixed or whitespace-modified instructions were changed")
		}
	}
}

func TestPreparePreservesRawItemsAndDoesNotDuplicatePrefix(t *testing.T) {
	instructions := defaultInstructions(t, "gpt-6.2-sol")
	encoded, _ := json.Marshal(instructions)
	body := []byte(`{"model":"gpt-6.2-sol","instructions":` + string(encoded) + `,"input":[{"role":"developer","content":[{"type":"input_text","text":` + string(encoded) + `}]},{"type":"function_call_output","call_id":"c1","output":"ok","counter":9007199254740993}],"metadata":{"counter":9007199254740993},"tools":[{"type":"function","name":"tool"}]}`)
	cache := codexcache.New(codexcache.Options{})
	rewritten, pending := cache.Prepare(body, codexcache.Identity{})
	if pending == nil {
		t.Fatal("existing default prefix was not recognized")
	}
	var got map[string]json.RawMessage
	_ = json.Unmarshal(rewritten, &got)
	var input []json.RawMessage
	_ = json.Unmarshal(got["input"], &input)
	if len(input) != 2 || string(input[1]) != `{"type":"function_call_output","call_id":"c1","output":"ok","counter":9007199254740993}` || string(got["metadata"]) != `{"counter":9007199254740993}` {
		t.Fatalf("raw input or large integer changed: %s", rewritten)
	}
	again, next := cache.Prepare(rewritten, codexcache.Identity{})
	if string(again) != string(rewritten) || next != nil {
		t.Fatal("already rewritten request was changed again")
	}
}

func TestPrepareSkipsUnknownInputAndStateShapes(t *testing.T) {
	instructions := defaultInstructions(t, "gpt-6.2-sol")
	for _, input := range []any{nil, "hello", map[string]any{"role": "user"}, []any{nil}, []any{"hello"}, []any{map[string]any{"type": "compaction"}}, []any{map[string]any{"type": "item_reference", "id": "msg_old"}}} {
		body := requestBody(t, map[string]any{"model": "gpt-6.2-sol", "instructions": instructions, "input": input})
		got, pending := codexcache.New(codexcache.Options{}).Prepare(body, codexcache.Identity{})
		if string(got) != string(body) || pending != nil {
			t.Fatalf("unsupported input %v was changed", input)
		}
	}
	for _, field := range []string{"conversation", "context_management", "previous_response_id"} {
		body := requestBody(t, map[string]any{"model": "gpt-6.2-sol", "instructions": instructions, "input": []any{}, field: "unknown"})
		got, pending := codexcache.New(codexcache.Options{}).Prepare(body, codexcache.Identity{})
		if string(got) != string(body) || pending != nil {
			t.Fatalf("unverified state field %s was changed", field)
		}
	}
}

func TestPrepareMovesKnownDefaultsForExactModels(t *testing.T) {
	for _, model := range []string{"gpt-6.2-sol", "gpt-6.2-astra"} {
		t.Run(model, func(t *testing.T) {
			instructions := defaultInstructions(t, model)
			body := requestBody(t, map[string]any{
				"model": model, "instructions": instructions,
				"input": []any{map[string]any{"role": "user", "content": "hello"}},
			})
			cache := codexcache.New(codexcache.Options{})
			rewritten, pending := cache.Prepare(body, codexcache.Identity{AccountID: 12})
			if pending == nil {
				t.Fatal("known default was not prepared for completion tracking")
			}
			var got struct {
				Model        string `json:"model"`
				Instructions string `json:"instructions"`
				Input        []struct {
					Role    string          `json:"role"`
					Content json.RawMessage `json:"content"`
				} `json:"input"`
			}
			if err := json.Unmarshal(rewritten, &got); err != nil {
				t.Fatal(err)
			}
			if got.Model != model || got.Instructions != "" || len(got.Input) != 2 || got.Input[0].Role != "developer" || got.Input[1].Role != "user" {
				t.Fatalf("unexpected rewritten request: model=%q instructions bytes=%d input=%d", got.Model, len(got.Instructions), len(got.Input))
			}
			var content []struct {
				Type string `json:"type"`
				Text string `json:"text"`
			}
			if err := json.Unmarshal(got.Input[0].Content, &content); err != nil || len(content) != 1 || content[0].Type != "input_text" || content[0].Text != instructions {
				t.Fatal("developer prefix did not preserve the exact known default")
			}
		})
	}
}
