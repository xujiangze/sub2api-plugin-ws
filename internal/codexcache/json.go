package codexcache

import (
	"bytes"
	"encoding/json"
	"io"
	"strconv"
	"unicode/utf8"
)

// Duplicate keys, invalid UTF-8 and unpaired surrogates can be decoded lossily.
// Only run this stricter check after the cheap model/default gates have matched.
func unambiguousJSON(data []byte) bool {
	if !utf8.Valid(data) || !pairedSurrogateEscapes(data) {
		return false
	}
	decoder := json.NewDecoder(bytes.NewReader(data))
	decoder.UseNumber()
	if !uniqueValue(decoder, 0) {
		return false
	}
	_, err := decoder.Token()
	return err == io.EOF
}

// encoding/json replaces lone UTF-16 surrogate escapes with U+FFFD rather than
// rejecting them. Inspect the source before decoding, consuming whole escapes so
// that a literal backslash followed by "u" is not mistaken for a Unicode escape.
// The decoder below remains responsible for the rest of the JSON grammar.
func pairedSurrogateEscapes(data []byte) bool {
	inString := false
	for i := 0; i < len(data); i++ {
		if data[i] == '"' {
			inString = !inString
			continue
		}
		if !inString || data[i] != '\\' {
			continue
		}
		i++
		if i >= len(data) {
			return false
		}
		if data[i] != 'u' {
			continue
		}
		if len(data)-i < 5 {
			return false
		}
		unit, err := strconv.ParseUint(string(data[i+1:i+5]), 16, 16)
		if err != nil {
			return false
		}
		i += 4
		switch {
		case unit >= 0xdc00 && unit <= 0xdfff:
			return false
		case unit >= 0xd800 && unit <= 0xdbff:
			if len(data)-i < 7 || data[i+1] != '\\' || data[i+2] != 'u' {
				return false
			}
			low, err := strconv.ParseUint(string(data[i+3:i+7]), 16, 16)
			if err != nil || low < 0xdc00 || low > 0xdfff {
				return false
			}
			i += 6
		}
	}
	return true
}

func uniqueValue(decoder *json.Decoder, depth int) bool {
	if depth > 128 {
		return false
	}
	token, err := decoder.Token()
	if err != nil {
		return false
	}
	delimiter, compound := token.(json.Delim)
	if !compound {
		return true
	}
	switch delimiter {
	case '{':
		keys := make(map[string]bool)
		for decoder.More() {
			token, err := decoder.Token()
			key, ok := token.(string)
			if err != nil || !ok || keys[key] {
				return false
			}
			keys[key] = true
			if !uniqueValue(decoder, depth+1) {
				return false
			}
		}
		end, err := decoder.Token()
		return err == nil && end == json.Delim('}')
	case '[':
		for decoder.More() {
			if !uniqueValue(decoder, depth+1) {
				return false
			}
		}
		end, err := decoder.Token()
		return err == nil && end == json.Delim(']')
	default:
		return false
	}
}

func jsonString(raw json.RawMessage) (string, bool) {
	var text string
	if len(raw) == 0 || bytes.Equal(bytes.TrimSpace(raw), []byte("null")) || json.Unmarshal(raw, &text) != nil {
		return "", false
	}
	return text, true
}

func supportedInput(item json.RawMessage) bool {
	var fields map[string]json.RawMessage
	if json.Unmarshal(item, &fields) != nil || fields == nil {
		return false
	}
	typ, exists := fields["type"]
	kind := ""
	if exists {
		var ok bool
		kind, ok = jsonString(typ)
		if !ok {
			return false
		}
	}
	switch kind {
	case "", "message":
		role, ok := jsonString(fields["role"])
		if !ok || (role != "user" && role != "assistant" && role != "developer" && role != "system") {
			return false
		}
		if _, ok := jsonString(fields["content"]); ok {
			return true
		}
		var content []json.RawMessage
		if json.Unmarshal(fields["content"], &content) != nil || content == nil {
			return false
		}
		for _, part := range content {
			var fields map[string]json.RawMessage
			if json.Unmarshal(part, &fields) != nil || fields == nil {
				return false
			}
			kind, _ := jsonString(fields["type"])
			switch kind {
			case "input_text", "output_text":
				if _, ok := jsonString(fields["text"]); !ok {
					return false
				}
			case "input_image", "input_file", "input_audio", "refusal":
				// Preserve supported opaque payloads rather than decoding media.
			default:
				return false
			}
		}
		return true
	case "function_call", "function_call_output", "custom_tool_call", "custom_tool_call_output", "reasoning", "additional_tools":
		return true
	default:
		return false
	}
}

func hasDefaultPrefix(item json.RawMessage, instructions string) bool {
	var fields map[string]json.RawMessage
	if json.Unmarshal(item, &fields) != nil {
		return false
	}
	role, _ := jsonString(fields["role"])
	if role != "developer" {
		return false
	}
	if raw, exists := fields["type"]; exists {
		if typ, ok := jsonString(raw); !ok || typ != "message" {
			return false
		}
	}
	if text, ok := jsonString(fields["content"]); ok {
		return text == instructions
	}
	var content []map[string]json.RawMessage
	if json.Unmarshal(fields["content"], &content) != nil || len(content) != 1 {
		return false
	}
	typ, _ := jsonString(content[0]["type"])
	text, ok := jsonString(content[0]["text"])
	return typ == "input_text" && ok && text == instructions
}

func defaultPrefix(instructions string) json.RawMessage {
	text, _ := json.Marshal(instructions)
	return json.RawMessage(`{"role":"developer","content":[{"type":"input_text","text":` + string(text) + `}]}`)
}
