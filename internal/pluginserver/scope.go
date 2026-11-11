package pluginserver

import (
	"encoding/json"
	"net/http"
	"strings"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
)

func webSocketRequestScope(header http.Header, payload []byte) wsbridge.RequestScope {
	var body struct {
		Model          json.RawMessage `json:"model"`
		ServiceTier    json.RawMessage `json:"service_tier"`
		PromptCacheKey json.RawMessage `json:"prompt_cache_key"`
		ClientMetadata json.RawMessage `json:"client_metadata"`
	}
	if json.Unmarshal(payload, &body) != nil {
		return wsbridge.RequestScope{}
	}
	var metadata struct {
		ThreadID     json.RawMessage `json:"thread_id"`
		TurnMetadata json.RawMessage `json:"x-codex-turn-metadata"`
	}
	_ = json.Unmarshal(body.ClientMetadata, &metadata)

	// Parent/header identity must not hide a distinct child identity in the body.
	return wsbridge.NewRequestScope(wsbridge.RequestIdentity{
		Model:          scopeString(body.Model),
		ServiceTier:    scopeString(body.ServiceTier),
		PromptCacheKey: scopeString(body.PromptCacheKey),
		HeaderThread:   scopeThreadID([]byte(header.Get("X-Codex-Turn-Metadata"))),
		BodyThread:     scopeString(metadata.ThreadID),
		EmbeddedThread: scopeThreadID(metadata.TurnMetadata),
	})
}

func scopeString(raw json.RawMessage) string {
	var value string
	if json.Unmarshal(raw, &value) != nil {
		return ""
	}
	if strings.TrimSpace(value) == "" {
		return ""
	}
	return value
}

func scopeThreadID(raw json.RawMessage) string {
	if value := scopeString(raw); value != "" {
		raw = []byte(value)
	}
	var metadata struct {
		ThreadID json.RawMessage `json:"thread_id"`
	}
	if json.Unmarshal(raw, &metadata) != nil {
		return ""
	}
	return scopeString(metadata.ThreadID)
}
