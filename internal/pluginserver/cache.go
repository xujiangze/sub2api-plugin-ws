package pluginserver

import (
	"bytes"
	"crypto/sha256"
	"encoding/json"
	"hash"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

func prepareCachedInstructions(cache *codexcache.Cache, start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config, header http.Header, proxyIdentity [sha256.Size]byte, effectiveHost string, sessionKeys ...string) ([]byte, *codexcache.Pending) {
	if !cfg.GPT62CacheDefaultInstructions || cache == nil || start == nil || !start.GetHasBody() ||
		start.GetPlatform() != "openai" || start.GetAccountType() != "oauth" || start.GetMethod() != http.MethodPost ||
		!isJSONContentType(header.Get("Content-Type")) {
		return body, nil
	}
	u, err := url.Parse(start.GetUrl())
	if err != nil || (u.Scheme != "https" && u.Scheme != "http") || !strings.HasSuffix(strings.TrimSuffix(u.EscapedPath(), "/"), "/responses") {
		return body, nil
	}
	upstream := sha256.New()
	for _, value := range []string{u.String(), effectiveHost} {
		writeIdentityField(upstream, value)
	}
	_, _ = upstream.Write(proxyIdentity[:])
	for _, name := range []string{"Authorization", "Chatgpt-Account-Id", "Openai-Organization", "Openai-Project"} {
		writeIdentityHeader(upstream, header, name)
	}

	// Keep the same identity across HTTP, WS, and fallback; never include turn IDs.
	scope := sha256.New()
	if len(sessionKeys) != 0 && sessionKeys[0] != "" {
		writeIdentityField(scope, "plus-pool-session")
		writeIdentityField(scope, sessionKeys[0])
	}
	for _, name := range []string{"Session-Id", "Conversation-Id", "Session_id", "Conversation_id", "Thread-Id", "X-Codex-Installation-Id", "X-Codex-Window-Id", "X-Codex-Routing-Hint"} {
		writeIdentityHeader(scope, header, name)
	}
	writeIdentityField(scope, scopeThreadID([]byte(header.Get("X-Codex-Turn-Metadata"))))
	var fields map[string]json.RawMessage
	if json.Unmarshal(body, &fields) != nil {
		return body, nil
	}
	for _, name := range []string{"prompt_cache_key", "service_tier", "client_metadata", "metadata"} {
		// Keep stable thread selectors separate; per-turn metadata is not identity.
		writeIdentityField(scope, name)
		if name == "client_metadata" || name == "metadata" {
			var metadata map[string]json.RawMessage
			if raw, exists := fields[name]; exists {
				if json.Unmarshal(raw, &metadata) != nil || metadata == nil {
					return body, nil
				}
				writeIdentityField(scope, scopeString(metadata["thread_id"]))
				writeIdentityField(scope, scopeThreadID(metadata["x-codex-turn-metadata"]))
			}
		} else {
			writeIdentityField(scope, scopeString(fields[name]))
		}
	}
	identity := codexcache.Identity{AccountID: start.GetAccountId()}
	copy(identity.Upstream[:], upstream.Sum(nil))
	copy(identity.Scope[:], scope.Sum(nil))
	return cache.Prepare(body, identity)
}

func writeIdentityHeader(h hash.Hash, header http.Header, name string) {
	writeIdentityField(h, name)
	values := header.Values(name)
	writeIdentityField(h, strconv.Itoa(len(values)))
	for _, value := range values {
		writeIdentityField(h, value)
	}
}

func writeIdentityField(h hash.Hash, value string) {
	_, _ = io.WriteString(h, strconv.Itoa(len(value)))
	_, _ = h.Write([]byte{':'})
	_, _ = io.WriteString(h, value)
}

func observeWSDocument(observer *codexcache.Observer, doc []byte) {
	if observer == nil {
		return
	}
	// Feed lines lazily: bytes.Split would allocate a slice for every newline
	// before the observer can enforce its per-event bound.
	for {
		line, rest, found := bytes.Cut(doc, []byte{'\n'})
		observer.Write([]byte("data: "))
		observer.Write(line)
		observer.Write([]byte{'\n'})
		if !found {
			break
		}
		doc = rest
	}
	observer.Write([]byte{'\n'})
}

func replaceRequestBody(req *http.Request, body []byte) {
	req.Body = io.NopCloser(bytes.NewReader(body))
	req.GetBody = func() (io.ReadCloser, error) {
		return io.NopCloser(bytes.NewReader(body)), nil
	}
	req.ContentLength = int64(len(body))
	req.Header.Del("Content-Length")
}
