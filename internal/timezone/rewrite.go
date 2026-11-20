package timezone

import (
	"bytes"
	"encoding/json"
	"net/http"
	"regexp"
	"strings"
	"unicode"
)

// 受支持的时区请求头（规范化 MIME 名称）。仅替换已存在字段，绝不主动新增。
var timezoneHeaderKeys = [...]string{
	"Oai-Client-Timezone",
	"X-Openai-Timezone",
	"X-Timezone",
}

func isTimezoneHeader(key string) bool {
	canonical := http.CanonicalHeaderKey(key)
	for _, target := range timezoneHeaderKeys {
		if canonical == target {
			return true
		}
	}
	return false
}

// HasTimezoneHeader 判断请求头中是否包含任一受支持的时区头。
func HasTimezoneHeader(headers http.Header) bool {
	for key := range headers {
		if isTimezoneHeader(key) {
			return true
		}
	}
	return false
}

// RewriteHeaders 原地替换请求头中已存在的受支持时区头。
// 不主动新增缺失的请求头；tz 不合法时不做修改。返回是否实际改写。
func RewriteHeaders(headers http.Header, tz string) bool {
	if headers == nil || !IsAllowed(tz) {
		return false
	}
	changed := false
	for key, vals := range headers {
		if !isTimezoneHeader(key) {
			continue
		}
		if len(vals) == 1 && vals[0] == tz {
			continue
		}
		headers[key] = []string{tz}
		changed = true
	}
	return changed
}

// 仅解析字段边界：environment_context 呈类 XML 形态，但 subagents、network、cwd
// 等字段内部可能包含未转义的 `&`、`<`，对本改写器视为不透明内容。
var environmentFieldStart = regexp.MustCompile(`^<([A-Za-z_][A-Za-z0-9_.:-]*)(?:[ \t\r\n]+(?:[^<>"']|"[^"]*"|'[^']*')*)?[ \t\r\n]*/?>`)

func findEnvironmentFieldEnd(text, name string) (start, end int) {
	prefix := "</" + name
	for offset := 0; offset < len(text); {
		index := strings.Index(text[offset:], prefix)
		if index < 0 {
			break
		}
		start = offset + index
		offset = start + len(prefix)
		rest := strings.TrimLeft(text[offset:], " \t\r\n")
		if strings.HasPrefix(rest, ">") {
			return start, len(text) - len(rest) + 1
		}
	}
	return -1, -1
}

// RewriteEnvironment 仅在整段 text 是完整、无嵌套、唯一非空 <timezone> 的
// <environment_context> 块时，原地替换 <timezone> 内部文本，保留所有其他标签
// （含 <current_date>）与原始空白。
// reason 取值："replaced" | "already_target" | "no_timezone" |
// "no_environment_context" | "invalid_environment_context"。
func RewriteEnvironment(text, tz string) (rewritten, previous, reason string) {
	trimmed := strings.TrimSpace(text)
	root := environmentFieldStart.FindStringSubmatchIndex(trimmed)
	if root == nil || trimmed[root[2]:root[3]] != "environment_context" {
		return text, "", "no_environment_context"
	}
	rootCloseStart, rootCloseEnd := findEnvironmentFieldEnd(trimmed[root[1]:], "environment_context")
	if strings.HasSuffix(trimmed[:root[1]], "/>") || rootCloseEnd != len(trimmed)-root[1] {
		return text, "", "invalid_environment_context"
	}
	content := trimmed[root[1] : root[1]+rootCloseStart]
	valueStart, valueEnd := -1, -1
	for offset := 0; offset < len(content); {
		rest := strings.TrimLeftFunc(content[offset:], unicode.IsSpace)
		offset = len(content) - len(rest)
		if rest == "" {
			break
		}
		field := environmentFieldStart.FindStringSubmatchIndex(rest)
		if field == nil {
			return text, "", "invalid_environment_context"
		}
		name := rest[field[2]:field[3]]
		if name == "environment_context" {
			return text, "", "invalid_environment_context"
		}
		selfClosing := strings.HasSuffix(rest[:field[1]], "/>")
		if name == "timezone" && (valueStart >= 0 || selfClosing) {
			return text, "", "invalid_environment_context"
		}
		offset += field[1]
		if selfClosing {
			continue
		}
		end, closeEnd := findEnvironmentFieldEnd(content[offset:], name)
		if end < 0 {
			return text, "", "invalid_environment_context"
		}
		if name == "timezone" {
			value := content[offset : offset+end]
			previous = strings.TrimSpace(value)
			if previous == "" || strings.Contains(value, "<") {
				return text, "", "invalid_environment_context"
			}
			valueStart = offset + len(value) - len(strings.TrimLeftFunc(value, unicode.IsSpace))
			valueEnd = offset + len(strings.TrimRightFunc(value, unicode.IsSpace))
		}
		offset += closeEnd
	}
	if valueStart < 0 {
		return text, "", "no_timezone"
	}
	if previous == tz {
		return text, previous, "already_target"
	}
	base := len(text) - len(strings.TrimLeftFunc(text, unicode.IsSpace)) + root[1]
	return text[:base+valueStart] + tz + text[base+valueEnd:], previous, "replaced"
}

var (
	needleEnvContext  = []byte("environment_context")
	needleUserLoc     = []byte("user_location")
)

// HasBodyTimezoneTarget 快速判断 JSON 请求体中是否确实包含可改写的时区目标
// （user 消息内完整 <environment_context><timezone> 或 web_search* 工具的
// user_location.timezone），用于在 egress_auto 模式下跳过无目标请求的外部探测。
func HasBodyTimezoneTarget(body []byte) bool {
	if len(body) == 0 {
		return false
	}
	hasEnv := bytes.Contains(body, needleEnvContext)
	hasLoc := bytes.Contains(body, needleUserLoc)
	if !hasEnv && !hasLoc {
		return false
	}
	var root map[string]json.RawMessage
	if json.Unmarshal(body, &root) != nil {
		return false
	}
	if hasEnv {
		if rawInput, ok := root["input"]; ok && hasInputTimezoneTarget(rawInput) {
			return true
		}
	}
	if hasLoc {
		if rawTools, ok := root["tools"]; ok && hasToolsTimezoneTarget(rawTools) {
			return true
		}
	}
	return false
}

func hasInputTimezoneTarget(rawInput json.RawMessage) bool {
	var items []json.RawMessage
	if json.Unmarshal(rawInput, &items) != nil {
		return false
	}
	for _, rawItem := range items {
		if !bytes.Contains(rawItem, needleEnvContext) {
			continue
		}
		var item map[string]json.RawMessage
		if json.Unmarshal(rawItem, &item) != nil {
			continue
		}
		if jsonString(item["role"]) != "user" {
			continue
		}
		rawContent, ok := item["content"]
		if !ok {
			continue
		}
		if text, ok := parseJSONString(rawContent); ok {
			_, _, reason := RewriteEnvironment(text, "")
			if reason == "replaced" || reason == "already_target" {
				return true
			}
			continue
		}
		var parts []json.RawMessage
		if json.Unmarshal(rawContent, &parts) != nil {
			continue
		}
		for _, rawPart := range parts {
			if !bytes.Contains(rawPart, needleEnvContext) {
				continue
			}
			var part map[string]json.RawMessage
			if json.Unmarshal(rawPart, &part) != nil {
				continue
			}
			if jsonString(part["type"]) != "input_text" {
				continue
			}
			if text, ok := parseJSONString(part["text"]); ok {
				_, _, reason := RewriteEnvironment(text, "")
				if reason == "replaced" || reason == "already_target" {
					return true
				}
			}
		}
	}
	return false
}

func hasToolsTimezoneTarget(rawTools json.RawMessage) bool {
	var tools []json.RawMessage
	if json.Unmarshal(rawTools, &tools) != nil {
		return false
	}
	for _, rawTool := range tools {
		if !bytes.Contains(rawTool, needleUserLoc) {
			continue
		}
		var tool map[string]json.RawMessage
		if json.Unmarshal(rawTool, &tool) != nil {
			continue
		}
		kind := jsonString(tool["type"])
		if kind != "web_search" && !strings.HasPrefix(kind, "web_search_") {
			continue
		}
		var loc map[string]json.RawMessage
		if json.Unmarshal(tool["user_location"], &loc) != nil {
			continue
		}
		if _, ok := parseJSONString(loc["timezone"]); ok {
			return true
		}
	}
	return false
}

// RewriteBody 按 sub2api-bps 保守规则改写 OpenAI Responses JSON 请求体中的时区：
//  1. input[] 中 role=="user" 的独立完整 <environment_context> 块内唯一 <timezone>；
//  2. tools[] 中 type=="web_search" 或前缀 "web_search_" 已有的 user_location.timezone。
//
// 不新增缺失字段、不改 <current_date>、不改普通文本；未发生任何替换时原样返回
// 输入切片（零重编码）。绝不修改调用方传入切片的底层字节。
func RewriteBody(body []byte, tz string) ([]byte, bool) {
	if len(body) == 0 || !IsAllowed(tz) {
		return body, false
	}
	hasEnv := bytes.Contains(body, needleEnvContext)
	hasLoc := bytes.Contains(body, needleUserLoc)
	if !hasEnv && !hasLoc {
		return body, false
	}
	var root map[string]json.RawMessage
	if json.Unmarshal(body, &root) != nil || root == nil {
		return body, false
	}

	changed := false
	if hasEnv {
		if rawInput, ok := root["input"]; ok {
			if updated, ok := rewriteInputJSON(rawInput, tz); ok {
				root["input"] = updated
				changed = true
			}
		}
	}
	if hasLoc {
		if rawTools, ok := root["tools"]; ok {
			if updated, ok := rewriteToolsJSON(rawTools, tz); ok {
				root["tools"] = updated
				changed = true
			}
		}
	}
	if !changed {
		return body, false
	}
	out, err := marshalNoEscape(root)
	if err != nil {
		return body, false
	}
	return out, true
}

func rewriteInputJSON(rawInput json.RawMessage, tz string) (json.RawMessage, bool) {
	var items []json.RawMessage
	if json.Unmarshal(rawInput, &items) != nil {
		return rawInput, false
	}
	changed := false
	for i, rawItem := range items {
		if !bytes.Contains(rawItem, needleEnvContext) {
			continue
		}
		var item map[string]json.RawMessage
		if json.Unmarshal(rawItem, &item) != nil {
			continue
		}
		if jsonString(item["role"]) != "user" {
			continue
		}
		rawContent, ok := item["content"]
		if !ok {
			continue
		}
		itemChanged := false
		if text, ok := parseJSONString(rawContent); ok {
			next, _, reason := RewriteEnvironment(text, tz)
			if reason == "replaced" {
				if encoded, err := marshalNoEscape(next); err == nil {
					item["content"] = encoded
					itemChanged = true
				}
			}
		} else {
			var parts []json.RawMessage
			if json.Unmarshal(rawContent, &parts) == nil {
				partsChanged := false
				for j, rawPart := range parts {
					if !bytes.Contains(rawPart, needleEnvContext) {
						continue
					}
					var part map[string]json.RawMessage
					if json.Unmarshal(rawPart, &part) != nil {
						continue
					}
					if jsonString(part["type"]) != "input_text" {
						continue
					}
					text, ok := parseJSONString(part["text"])
					if !ok {
						continue
					}
					next, _, reason := RewriteEnvironment(text, tz)
					if reason != "replaced" {
						continue
					}
					encodedText, err := marshalNoEscape(next)
					if err != nil {
						continue
					}
					part["text"] = encodedText
					encodedPart, err := marshalNoEscape(part)
					if err != nil {
						continue
					}
					parts[j] = encodedPart
					partsChanged = true
				}
				if partsChanged {
					if encodedParts, err := marshalNoEscape(parts); err == nil {
						item["content"] = encodedParts
						itemChanged = true
					}
				}
			}
		}
		if itemChanged {
			if encodedItem, err := marshalNoEscape(item); err == nil {
				items[i] = encodedItem
				changed = true
			}
		}
	}
	if !changed {
		return rawInput, false
	}
	out, err := marshalNoEscape(items)
	if err != nil {
		return rawInput, false
	}
	return out, true
}

func rewriteToolsJSON(rawTools json.RawMessage, tz string) (json.RawMessage, bool) {
	var tools []json.RawMessage
	if json.Unmarshal(rawTools, &tools) != nil {
		return rawTools, false
	}
	changed := false
	for i, rawTool := range tools {
		if !bytes.Contains(rawTool, needleUserLoc) {
			continue
		}
		var tool map[string]json.RawMessage
		if json.Unmarshal(rawTool, &tool) != nil {
			continue
		}
		kind := jsonString(tool["type"])
		if kind != "web_search" && !strings.HasPrefix(kind, "web_search_") {
			continue
		}
		var loc map[string]json.RawMessage
		if json.Unmarshal(tool["user_location"], &loc) != nil || loc == nil {
			continue
		}
		prev, ok := parseJSONString(loc["timezone"])
		if !ok || prev == tz {
			continue
		}
		encodedTZ, err := marshalNoEscape(tz)
		if err != nil {
			continue
		}
		loc["timezone"] = encodedTZ
		encodedLoc, err := marshalNoEscape(loc)
		if err != nil {
			continue
		}
		tool["user_location"] = encodedLoc
		encodedTool, err := marshalNoEscape(tool)
		if err != nil {
			continue
		}
		tools[i] = encodedTool
		changed = true
	}
	if !changed {
		return rawTools, false
	}
	out, err := marshalNoEscape(tools)
	if err != nil {
		return rawTools, false
	}
	return out, true
}

func jsonString(raw json.RawMessage) string {
	s, _ := parseJSONString(raw)
	return s
}

func parseJSONString(raw json.RawMessage) (string, bool) {
	if len(raw) == 0 {
		return "", false
	}
	var s string
	if err := json.Unmarshal(raw, &s); err != nil {
		return "", false
	}
	return s, true
}

// marshalNoEscape 禁用 HTML 转义，避免把 <environment_context> 转义成 \u003c。
func marshalNoEscape(v any) (json.RawMessage, error) {
	var buf bytes.Buffer
	enc := json.NewEncoder(&buf)
	enc.SetEscapeHTML(false)
	if err := enc.Encode(v); err != nil {
		return nil, err
	}
	return bytes.TrimSuffix(buf.Bytes(), []byte{'\n'}), nil
}
