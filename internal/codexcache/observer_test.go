package codexcache

import (
	"bytes"
	"strings"
	"testing"
)

func TestCompletedEventID(t *testing.T) {
	doc := []byte(`{"type":"response.completed","response":{"id":"resp_completed","status":"completed","model":"ignored-model"}}`)
	if got := CompletedEventID(doc); got != "resp_completed" {
		t.Fatalf("CompletedEventID() = %q, want resp_completed", got)
	}
}

func TestObserverJSON(t *testing.T) {
	for _, tc := range []struct {
		name        string
		contentType string
		doc         string
		want        string
	}{
		{"response object", "application/json", `{"object":"response","id":"resp_json","status":"completed"}`, "resp_json"},
		{"parameters", "Application/JSON; charset=utf-8", ` {"id":"resp_json","status":"completed"} `, "resp_json"},
		{"missing status", "application/json", `{"id":"resp_bad"}`, ""},
		{"failed", "application/json", `{"id":"resp_bad","status":"failed"}`, ""},
		{"incomplete", "application/json", `{"id":"resp_bad","status":"incomplete"}`, ""},
		{"wrong object", "application/json", `{"object":"chat.completion","id":"resp_bad","status":"completed"}`, ""},
		{"compaction output", "application/json", `{"id":"resp_bad","status":"completed","output":[{"type":"compaction"}]}`, ""},
		{"compaction transformation", "application/json", `{"id":"resp_bad","status":"completed","input_transformations":[{"type":"compaction"}]}`, ""},
		{"malformed", "application/json", `{"id":"resp_bad","status":"completed",}`, ""},
		{"truncated", "application/json", `{"id":"resp_bad","status":"completed"`, ""},
		{"multiple objects", "application/json", `{"id":"resp_bad","status":"completed"}{}`, ""},
		{"null", "application/json", `null`, ""},
		{"array", "application/json", `[{"id":"resp_bad","status":"completed"}]`, ""},
		{"empty", "application/json", "", ""},
		{"unsupported", "text/plain", `{"id":"resp_bad","status":"completed"}`, ""},
		{"missing type", "", `{"id":"resp_bad","status":"completed"}`, ""},
		{"malformed type", "application/json;broken", `{"id":"resp_bad","status":"completed"}`, ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			for _, chunkSize := range []int{1, 7, len(tc.doc) + 1} {
				o := NewObserver(tc.contentType)
				observerWriteChunks(t, o, []byte(tc.doc), chunkSize)
				if got := o.CompletedID(); got != tc.want {
					t.Fatalf("chunk size %d: CompletedID() = %q, want %q", chunkSize, got, tc.want)
				}
				if got := o.CompletedID(); got != tc.want {
					t.Fatalf("CompletedID() is not repeatable: got %q, want %q", got, tc.want)
				}
			}
		})
	}
}

func TestObserverJSONSizeBound(t *testing.T) {
	const limit = 1 << 20
	base := `{"id":"resp_limit","status":"completed","padding":""}`
	atLimit := strings.Replace(base, `"padding":""`, `"padding":"`+strings.Repeat("x", limit-len(base))+`"`, 1)
	for _, tc := range []struct {
		name string
		doc  string
		want string
	}{
		{"exact limit", atLimit, "resp_limit"},
		{"over limit", atLimit + " ", ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			o := NewObserver("application/json")
			observerWriteChunks(t, o, []byte(tc.doc), 4093)
			if got := o.CompletedID(); got != tc.want {
				t.Fatalf("CompletedID() = %q, want %q", got, tc.want)
			}
		})
	}
	if got := CompletedEventID([]byte(`{"type":"response.completed","response":{"id":"resp_bad","status":"completed"},"padding":"` + strings.Repeat("x", limit) + `"}`)); got != "" {
		t.Fatalf("oversized CompletedEventID() = %q, want empty", got)
	}
}

func TestObserverSSE(t *testing.T) {
	const completed = `{"type":"response.completed","response":{"id":"resp_stream_世界","status":"completed"}}`
	const frame = "data: " + completed + "\n\n"
	for _, tc := range []struct {
		name string
		doc  string
		want string
	}{
		{"completion", frame, "resp_stream_世界"},
		{"done suffix", frame + "data: [DONE]\n\n", "resp_stream_世界"},
		{"crlf multiline", ": heartbeat\r\nevent: response.completed\r\ndata: {\"type\":\"response.completed\",\r\ndata: \"response\":{\"id\":\"resp_multiline\",\"status\":\"completed\"}}\r\n\r\ndata: [DONE]\r\n\r\n", "resp_multiline"},
		{"cr only and no optional space", "data:" + completed + "\r\r", "resp_stream_世界"},
		{"unknown events", "event: extension\ndata: {\"type\":\"extension\",\"response\":\"not a response object\"}\n\n" + frame + "data: {\"type\":\"extension\"}\n\n", "resp_stream_世界"},
		{"done event", "data: {\"type\":\"response.done\",\"response\":{\"id\":\"resp_done\",\"status\":\"completed\"}}\n\n", "resp_done"},
		{"done missing status", "data: {\"type\":\"response.done\",\"response\":{\"id\":\"resp_bad\"}}\n\n", ""},
		{"only done marker", "data: [DONE]\n\n", ""},
		{"done before completion", "data: [DONE]\n\n" + frame, ""},
		{"missing blank boundary", "data: " + completed + "\n", ""},
		{"no newline", "data: " + completed, ""},
		{"truncated json", "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_bad\"}\n\n", ""},
		{"corruption before completion", "data: not-json\n\n" + frame, ""},
		{"corruption after completion", frame + "data: {broken}\n\n", ""},
		{"truncated tail", frame + "data: {\"type\":\"response.failed\"", ""},
		{"second completed", frame + frame, ""},
		{"second done terminal", frame + "data: {\"type\":\"response.done\",\"response\":{\"id\":\"resp_stream_世界\",\"status\":\"completed\"}}\n\n", ""},
		{"failed before completion", "data: {\"type\":\"response.failed\"}\n\n" + frame, ""},
		{"failed after completion", frame + "data: {\"type\":\"response.failed\"}\n\n", ""},
		{"incomplete after completion", frame + "data: {\"type\":\"response.incomplete\"}\n\n", ""},
		{"error after completion", frame + "data: {\"type\":\"error\"}\n\n", ""},
		{"cancelled after completion", frame + "data: {\"type\":\"response.cancelled\"}\n\n", ""},
		{"sse error label", frame + "event: error\ndata: {\"message\":\"failed\"}\n\n", ""},
		{"failed nested status", "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_bad\",\"status\":\"failed\"}}\n\n", ""},
		{"header alone cannot complete", "event: response.completed\ndata: {\"response\":{\"id\":\"resp_bad\",\"status\":\"completed\"}}\n\n", ""},
		{"compaction output", "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_bad\",\"status\":\"completed\",\"output\":[{\"type\":\"compaction\"}]}}\n\n", ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			for _, chunkSize := range []int{1, 2, 7, len(tc.doc) + 1} {
				o := NewObserver("text/event-stream; charset=utf-8")
				observerWriteChunks(t, o, []byte(tc.doc), chunkSize)
				if got := o.CompletedID(); got != tc.want {
					t.Fatalf("chunk size %d: CompletedID() = %q, want %q", chunkSize, got, tc.want)
				}
			}
		})
	}
}

func TestObserverSSEBoundsEachEventNotWholeStream(t *testing.T) {
	const frame = "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_bounded\",\"status\":\"completed\"}}\n\n"
	for _, tc := range []struct {
		name string
		doc  string
		want string
	}{
		{"oversized line", ":" + strings.Repeat("x", 1<<20) + "\n\n" + frame, ""},
		{"oversized event", strings.Repeat(":"+strings.Repeat("x", 4095)+"\n", 257) + "\n" + frame, ""},
		{"many small events", strings.Repeat("data: {\"type\":\"response.output_text.delta\",\"delta\":\""+strings.Repeat("x", 1000)+"\"}\n\n", 2100) + frame, "resp_bounded"},
		{"oversized tail", frame + ":" + strings.Repeat("x", 1<<20) + "\n\n", ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			o := NewObserver("text/event-stream")
			observerWriteChunks(t, o, []byte(tc.doc), 8191)
			if got := o.CompletedID(); got != tc.want {
				t.Fatalf("CompletedID() = %q, want %q", got, tc.want)
			}
		})
	}
}

func TestObserverAndCompletedEventRejectAmbiguousResponse(t *testing.T) {
	for _, tc := range []struct {
		name string
		doc  string
	}{
		{"duplicate id", `{"id":"resp_failed","id":"resp_other","status":"completed"}`},
		{"duplicate status", `{"id":"resp_failed","status":"failed","status":"completed"}`},
		{"escaped duplicate id", `{"id":"resp_failed","i\u0064":"resp_other","status":"completed"}`},
		{"nested duplicate key", `{"id":"resp_failed","status":"completed","output":[{"type":"compaction","type":"message"}]}`},
		{"unknown nested duplicate key", `{"id":"resp_failed","status":"completed","metadata":{"a":1,"a":2}}`},
		{"wrong id case", `{"ID":"resp_failed","status":"completed"}`},
		{"wrong status case", `{"id":"resp_failed","Status":"completed"}`},
		{"status case collision", `{"id":"resp_failed","status":"failed","STATUS":"completed"}`},
		{"wrong error case", `{"id":"resp_failed","status":"completed","Error":null}`},
		{"wrong output case", `{"id":"resp_failed","status":"completed","Output":[{"type":"message"}]}`},
		{"wrong transformation case", `{"id":"resp_failed","status":"completed","Input_Transformations":[]}`},
		{"wrong item type case", `{"id":"resp_failed","status":"completed","output":[{"Type":"message"}]}`},
		{"wrong model case", `{"id":"resp_failed","status":"completed","Model":"expected"}`},
		{"excessive nesting", `{"id":"resp_failed","status":"completed","metadata":` + strings.Repeat("[", 130) + "0" + strings.Repeat("]", 130) + `}`},
	} {
		t.Run(tc.name, func(t *testing.T) {
			o := NewObserver("application/json")
			observerWriteChunks(t, o, []byte(tc.doc), 7)
			if got := o.CompletedID(); got != "" {
				t.Fatalf("JSON registered ambiguous response %q", got)
			}
			event := `{"type":"response.completed","response":` + tc.doc + `}`
			if got := CompletedEventID([]byte(event)); got != "" {
				t.Fatalf("CompletedEventID registered ambiguous response %q", got)
			}
			o = NewObserver("text/event-stream")
			observerWriteChunks(t, o, []byte("data: "+event+"\n\n"), 7)
			if got := o.CompletedID(); got != "" {
				t.Fatalf("SSE registered ambiguous response %q", got)
			}
		})
	}
}

func TestObserverAndCompletedEventRejectAmbiguousEnvelope(t *testing.T) {
	for _, doc := range []string{
		`{"type":"response.completed","response":{"id":"resp_failed","status":"failed"},"response":{"status":"completed"}}`,
		`{"type":"response.failed","type":"response.completed","response":{"id":"resp_failed","status":"completed"}}`,
		`{"Type":"response.completed","response":{"id":"resp_failed","status":"completed"}}`,
		`{"type":"response.completed","Response":{"id":"resp_failed","status":"completed"}}`,
		`{"type":"response.completed","response":{"id":"resp_failed","status":"completed"},"Error":null}`,
	} {
		if got := CompletedEventID([]byte(doc)); got != "" {
			t.Errorf("CompletedEventID registered ambiguous envelope %q", got)
		}
		o := NewObserver("text/event-stream")
		observerWriteChunks(t, o, []byte("data: "+doc+"\n\n"), 7)
		if got := o.CompletedID(); got != "" {
			t.Errorf("SSE registered ambiguous envelope %q", got)
		}
	}
	// A later duplicate type must not hide failure behind an unknown extension.
	o := NewObserver("text/event-stream")
	o.Write([]byte("data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_completed\",\"status\":\"completed\"}}\n\n"))
	o.Write([]byte("data: {\"type\":\"response.failed\",\"type\":\"extension\"}\n\n"))
	if got := o.CompletedID(); got != "" {
		t.Fatalf("SSE ignored an ambiguous later failure: %q", got)
	}
}

func TestObserverDoesNotBorrowCreatedID(t *testing.T) {
	o := NewObserver("text/event-stream")
	o.Write([]byte("data: {\"type\":\"response.created\",\"response\":{\"id\":\"resp_created\",\"status\":\"in_progress\"}}\n\n"))
	o.Write([]byte("data: {\"type\":\"response.completed\",\"response\":{\"status\":\"completed\"}}\n\n"))
	if got := o.CompletedID(); got != "" {
		t.Fatalf("SSE borrowed created ID for incomplete terminal event: %q", got)
	}
}

func TestObserverAndCompletedEventExpectedModel(t *testing.T) {
	for _, tc := range []struct {
		name     string
		model    string
		expected []string
		want     string
	}{
		{"no expectation", `,"model":"other"`, nil, "resp_model"},
		{"matching model", `,"model":"expected"`, []string{"expected"}, "resp_model"},
		{"mismatching model", `,"model":"other"`, []string{"expected"}, ""},
		{"case mismatch", `,"model":"EXPECTED"`, []string{"expected"}, ""},
		{"absent model", "", []string{"expected"}, "resp_model"},
		{"empty model", `,"model":""`, []string{"expected"}, "resp_model"},
		{"null model", `,"model":null`, []string{"expected"}, ""},
		{"non string model", `,"model":42`, []string{"expected"}, ""},
		{"wrong model key case", `,"Model":"expected"`, []string{"expected"}, ""},
		{"empty expectation", `,"model":"other"`, []string{""}, "resp_model"},
		{"multiple expectations", `,"model":"expected"`, []string{"expected", "other"}, ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			response := `{"id":"resp_model","status":"completed"` + tc.model + `}`
			event := `{"type":"response.completed","response":` + response + `}`
			if got := CompletedEventID([]byte(event), tc.expected...); got != tc.want {
				t.Errorf("CompletedEventID() = %q, want %q", got, tc.want)
			}
			for _, mediaType := range []string{"application/json", "text/event-stream"} {
				o := NewObserver(mediaType, tc.expected...)
				doc := response
				if mediaType == "text/event-stream" {
					doc = "data: " + event + "\n\n"
				}
				observerWriteChunks(t, o, []byte(doc), 3)
				if got := o.CompletedID(); got != tc.want {
					t.Errorf("%s CompletedID() = %q, want %q", mediaType, got, tc.want)
				}
			}
		})
	}
}

func TestObserverKnownResponseIDMustMatchTerminal(t *testing.T) {
	for _, tc := range []struct {
		name   string
		events []string
		want   string
	}{
		{"created matches", []string{`{"type":"response.created","response":{"id":"resp_terminal"}}`}, "resp_terminal"},
		{"in progress matches", []string{`{"type":"response.in_progress","response":{"id":"resp_terminal"}}`}, "resp_terminal"},
		{"created conflicts", []string{`{"type":"response.created","response":{"id":"resp_other"}}`}, ""},
		{"in progress conflicts", []string{`{"type":"response.in_progress","response":{"id":"resp_other"}}`}, ""},
		{"known events conflict", []string{`{"type":"response.created","response":{"id":"resp_other"}}`, `{"type":"response.in_progress","response":{"id":"resp_terminal"}}`}, ""},
		{"created missing id", []string{`{"type":"response.created","response":{}}`}, "resp_terminal"},
		{"unknown response id ignored", []string{`{"type":"extension","response_id":"resp_other"}`}, "resp_terminal"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			o := NewObserver("text/event-stream")
			for _, event := range tc.events {
				observerWriteChunks(t, o, []byte("data: "+event+"\n\n"), 3)
			}
			o.Write([]byte("data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_terminal\",\"status\":\"completed\"}}\n\n"))
			if got := o.CompletedID(); got != tc.want {
				t.Fatalf("CompletedID() = %q, want %q", got, tc.want)
			}
		})
	}
}

func observerWriteChunks(t *testing.T, o *Observer, doc []byte, chunkSize int) {
	t.Helper()
	for start := 0; start < len(doc); start += chunkSize {
		end := start + chunkSize
		if end > len(doc) {
			end = len(doc)
		}
		chunk := doc[start:end]
		before := bytes.Clone(chunk)
		o.Write(chunk)
		if !bytes.Equal(chunk, before) {
			t.Fatal("observer mutated input bytes")
		}
	}
}
func TestCompletedEventIDRequiresTrustworthyCompletion(t *testing.T) {
	for _, tc := range []struct {
		name string
		doc  string
		want string
	}{
		{"done with status", `{"type":"response.done","response":{"id":"resp_done","status":"completed"}}`, "resp_done"},
		{"done without status", `{"type":"response.done","response":{"id":"resp_done"}}`, ""},
		{"missing status", `{"type":"response.completed","response":{"id":"resp_bad"}}`, ""},
		{"empty id", `{"type":"response.completed","response":{"id":"","status":"completed"}}`, ""},
		{"whitespace id", `{"type":"response.completed","response":{"id":"  ","status":"completed"}}`, ""},
		{"top level id", `{"type":"response.completed","id":"resp_bad","status":"completed"}`, ""},
		{"in progress", `{"type":"response.in_progress","response":{"id":"resp_bad","status":"completed"}}`, ""},
		{"failed status", `{"type":"response.completed","response":{"id":"resp_bad","status":"failed"}}`, ""},
		{"incomplete status", `{"type":"response.done","response":{"id":"resp_bad","status":"incomplete"}}`, ""},
		{"cancelled status", `{"type":"response.done","response":{"id":"resp_bad","status":"cancelled"}}`, ""},
		{"failed event", `{"type":"response.failed","response":{"id":"resp_bad","status":"completed"}}`, ""},
		{"error event", `{"type":"error","response":{"id":"resp_bad","status":"completed"}}`, ""},
		{"truncated", `{"type":"response.completed","response":{"id":"resp_bad","status":"completed"}`, ""},
		{"trailing json", `{"type":"response.completed","response":{"id":"resp_bad","status":"completed"}} {}`, ""},
		{"array", `[{"type":"response.completed","response":{"id":"resp_bad","status":"completed"}}]`, ""},
		{"null", `null`, ""},
		{"wrong object", `{"type":"response.completed","response":{"id":"resp_bad","status":"completed","object":"chat.completion"}}`, ""},
		{"compaction output", `{"type":"response.completed","response":{"id":"resp_bad","status":"completed","output":[{"type":"message"},{"type":"compaction"}]}}`, ""},
		{"compaction transformation", `{"type":"response.done","response":{"id":"resp_bad","status":"completed","input_transformations":[{"type":"compaction"}]}}`, ""},
		{"ordinary output", `{"type":"response.completed","response":{"id":"resp_good","status":"completed","object":"response","output":[{"type":"message","content":[]}]}}`, "resp_good"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			if got := CompletedEventID([]byte(tc.doc)); got != tc.want {
				t.Fatalf("CompletedEventID() = %q, want %q", got, tc.want)
			}
		})
	}
}
