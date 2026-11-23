package codexcache

import (
	"bytes"
	"encoding/json"
	"mime"
	"strings"
	"unicode/utf8"
)

const observerLimit = 1 << 20

// Observer inspects a bounded copy of response bytes without changing them. It
// is owned by one reader; callers must only ask for CompletedID after a clean
// HTTP EOF. It cannot infer transport errors from the bytes alone.
type Observer struct {
	jsonBody        bool
	sse             bool
	invalid         bool
	body            []byte
	line            []byte
	data            []byte
	eventType       string
	eventSize       int
	hasData         bool
	skipLF          bool
	done            bool
	id              string
	expectedModel   string
	knownID         string
	allowCompaction bool
}

// NewObserver enables observation only for supported, well-formed media types.
// Supply at most one expected model; an empty expectation disables matching.
func NewObserver(contentType string, expectedModel ...string) *Observer {
	mediaType, _, err := mime.ParseMediaType(contentType)
	o := &Observer{
		jsonBody: err == nil && mediaType == "application/json",
		sse:      err == nil && mediaType == "text/event-stream",
		invalid:  len(expectedModel) > 1,
	}
	if len(expectedModel) == 1 {
		o.expectedModel = expectedModel[0]
	}
	return o
}

// NewResponseObserver records successful response identity for egress routing,
// including completed compaction. Do not use it as instruction-cache proof:
// NewObserver deliberately rejects compaction because it can replace that state.
func NewResponseObserver(contentType string) *Observer {
	o := NewObserver(contentType)
	o.allowCompaction = true
	return o
}

// Write observes bytes synchronously and never retains the caller's buffer.
// Unsupported or oversized responses are silently ignored.
func (o *Observer) Write(p []byte) {
	if o == nil || o.invalid {
		return
	}
	if o.jsonBody {
		if len(p) > observerLimit-len(o.body) {
			o.abandon()
			return
		}
		o.body = append(o.body, p...)
		return
	}
	if !o.sse {
		return
	}
	for _, b := range p {
		if o.skipLF {
			o.skipLF = false
			if b == '\n' {
				continue
			}
		}
		if b == '\r' || b == '\n' {
			o.finishLine()
			o.skipLF = b == '\r'
		} else {
			if len(o.line) == observerLimit || o.eventSize == observerLimit {
				o.abandon()
				return
			}
			o.line = append(o.line, b)
			o.eventSize++
		}
		if o.invalid {
			return
		}
	}
}

func (o *Observer) abandon() {
	o.invalid = true
	o.id = ""
	o.knownID = ""
	o.body = nil
	o.line = nil
	o.data = nil
	o.eventType = ""
}

func (o *Observer) finishLine() {
	line := o.line
	o.line = o.line[:0]
	if len(line) == 0 {
		o.finishEvent()
		o.eventSize = 0
		o.data = o.data[:0]
		o.hasData = false
		o.eventType = ""
		return
	}
	// Count line separators toward the event limit, without depending on CRLF
	// versus LF. Comments and ignored fields count too.
	if o.eventSize == observerLimit || !utf8.Valid(line) {
		o.abandon()
		return
	}
	o.eventSize++
	if line[0] == ':' {
		return
	}
	field, value, _ := bytes.Cut(line, []byte(":"))
	if len(value) > 0 && value[0] == ' ' {
		value = value[1:]
	}
	switch string(field) {
	case "event":
		o.eventType = string(value)
	case "data":
		extra := len(value)
		if o.hasData {
			extra++
		}
		if extra > observerLimit-len(o.data) {
			o.abandon()
			return
		}
		if o.hasData {
			o.data = append(o.data, '\n')
		}
		o.data = append(o.data, value...)
		o.hasData = true
	}
}

func (o *Observer) finishEvent() {
	if observerFailureType(o.eventType) {
		o.abandon()
		return
	}
	if !o.hasData {
		return
	}
	if bytes.Equal(o.data, []byte("[DONE]")) {
		if o.id == "" || observerCompletedType(o.eventType) {
			o.abandon()
			return
		}
		o.done = true
		return
	}
	// Unknown event types need not share the response schema, but ambiguous
	// keys must never hide a failure or a second terminal event.
	if o.done || !unambiguousJSON(o.data) {
		o.abandon()
		return
	}
	envelope, ok := observerObject(o.data)
	eventType, typeOK := jsonString(envelope["type"])
	if !ok || (len(envelope["type"]) != 0 && !typeOK) || observerFailureType(eventType) {
		o.abandon()
		return
	}
	if eventType == "response.created" || eventType == "response.in_progress" {
		if raw, exists := envelope["response"]; exists {
			response, ok := observerObject(raw)
			if !ok {
				o.abandon()
				return
			}
			if raw, exists := response["id"]; exists {
				id, ok := jsonString(raw)
				if !ok || (id != "" && ((o.knownID != "" && o.knownID != id) || (o.id != "" && o.id != id))) {
					o.abandon()
					return
				}
				if id != "" {
					o.knownID = id
				}
			}
		}
	}
	if observerCompletedType(eventType) {
		id := completedEventID(o.data, o.expectedModel, o.allowCompaction)
		if o.id != "" || id == "" || (o.knownID != "" && o.knownID != id) {
			o.abandon()
			return
		}
		o.id = id
	} else if observerCompletedType(o.eventType) {
		o.abandon()
	}
}

func observerFailureType(eventType string) bool {
	switch eventType {
	case "error", "response.error", "response.failed", "response.incomplete", "response.cancelled", "response.canceled":
		return true
	default:
		return false
	}
}

// CompletedID returns an ID only when all observed bytes form a trustworthy
// completed response. Call only after the response body reaches EOF without an
// error, not after an early close or failed read.
func (o *Observer) CompletedID() string {
	if o == nil || o.invalid {
		return ""
	}
	if o.sse {
		// A terminal event is trusted only after its blank-line boundary. Any
		// trailing partial frame also makes an otherwise completed stream unsafe.
		if len(o.line) != 0 || o.eventSize != 0 || o.hasData {
			return ""
		}
		return o.id
	}
	if !o.jsonBody || !unambiguousJSON(o.body) {
		return ""
	}
	return observerResponseID(o.body, o.expectedModel, o.allowCompaction)
}

// CompletedEventID returns an ID only for an explicitly successful terminal
// event. A response.done event without status=completed is not trusted. An
// optional expected model rejects a different nonempty response model, while
// missing or empty response models remain compatible. Supply at most one.
func CompletedEventID(doc []byte, expectedModel ...string) string {
	if len(expectedModel) > 1 {
		return ""
	}
	model := ""
	if len(expectedModel) == 1 {
		model = expectedModel[0]
	}
	return completedEventID(doc, model, false)
}

func completedEventID(doc []byte, expectedModel string, allowCompaction bool) string {
	if len(doc) > observerLimit || !unambiguousJSON(doc) {
		return ""
	}
	event, ok := observerObject(doc)
	eventType, _ := jsonString(event["type"])
	if !ok || !observerCompletedType(eventType) || observerNonNull(event["error"]) {
		return ""
	}
	return observerResponseID(event["response"], expectedModel, allowCompaction)
}

func observerCompletedType(eventType string) bool {
	return eventType == "response.completed" || eventType == "response.done"
}

func observerNonNull(doc json.RawMessage) bool {
	return len(doc) != 0 && strings.TrimSpace(string(doc)) != "null"
}

// observerObject uses exact JSON names and rejects differently cased aliases
// of fields that influence trust. unambiguousJSON is checked at the document
// boundary, so decoding this map cannot silently discard duplicate members.
func observerObject(doc []byte) (map[string]json.RawMessage, bool) {
	var fields map[string]json.RawMessage
	if json.Unmarshal(doc, &fields) != nil || fields == nil {
		return nil, false
	}
	for key := range fields {
		for _, name := range []string{"type", "response", "id", "status", "object", "error", "output", "input_transformations", "incomplete_details", "model"} {
			if key != name && strings.EqualFold(key, name) {
				return nil, false
			}
		}
	}
	return fields, true
}

func observerResponseID(doc []byte, expectedModel string, allowCompaction bool) string {
	response, ok := observerObject(doc)
	id, idOK := jsonString(response["id"])
	status, _ := jsonString(response["status"])
	if !ok || !idOK || strings.TrimSpace(id) == "" || status != "completed" || observerNonNull(response["error"]) || observerNonNull(response["incomplete_details"]) {
		return ""
	}
	if raw, exists := response["model"]; exists {
		model, ok := jsonString(raw)
		if !ok || (expectedModel != "" && model != "" && model != expectedModel) {
			return ""
		}
	}
	if raw, exists := response["object"]; exists {
		if object, ok := jsonString(raw); !ok || object != "response" {
			return ""
		}
	}
	for _, name := range []string{"output", "input_transformations"} {
		if !observerNonNull(response[name]) {
			continue
		}
		var items []json.RawMessage
		if json.Unmarshal(response[name], &items) != nil {
			return ""
		}
		for _, item := range items {
			fields, ok := observerObject(item)
			if !ok {
				return ""
			}
			if raw, exists := fields["type"]; exists {
				if kind, ok := jsonString(raw); !ok || (kind == "compaction" && !allowCompaction) {
					return ""
				}
			}
		}
	}
	return id
}
