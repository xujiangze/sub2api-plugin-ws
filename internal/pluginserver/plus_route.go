package pluginserver

import (
	"bytes"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluspool"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

type plusRoute struct {
	lease *pluspool.Lease
	route transport.Route
}

func (s *Server) selectPlusRoute(start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config) (*plusRoute, error) {
	pool, assigned := cfg.PlusProxyPool(start.GetAccountId())
	if !assigned || s.plusPool == nil {
		return nil, nil
	}
	header := headersFromProto(start.GetHeaders())
	if !isPlusOAuth(header) {
		return nil, nil
	}
	for k, v := range cfg.ExtraHeaders {
		header.Set(k, v)
	}
	if !isPlusOAuth(header) {
		return nil, nil
	}
	session, previous := plusSessionIdentity(header, body)
	lease, err := s.plusPool.Acquire(start.GetAccountId(), pool.ID, pool.ProxyURLs, session, previous)
	if errors.Is(err, pluspool.ErrUnknownPrevious) {
		// A continuation from before activation has no known pool egress. Keep
		// the original proxy instead of moving its response chain to a new IP.
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	route, err := transport.NewRoute(lease.ProxyURL(), lease.SessionKey())
	if err != nil {
		lease.Release()
		return nil, errors.New("Plus 代理池出口无效")
	}
	return &plusRoute{lease: lease, route: route}, nil
}

func selectedPlusRoute(routes []*plusRoute) *plusRoute {
	if len(routes) != 0 {
		return routes[0]
	}
	return nil
}

func routeSessionKey(routes []*plusRoute) string {
	if route := selectedPlusRoute(routes); route != nil {
		return route.lease.SessionKey()
	}
	return ""
}

func requestProxy(cfg pluginconfig.Config, start *pluginv1.ForwardRequestStart, routes []*plusRoute) (*url.URL, string, error) {
	if route := selectedPlusRoute(routes); route != nil {
		return route.route.ProxyURL(), route.route.Key(), nil
	}
	return cfg.ResolveProxy(start.GetProxyUrl())
}

func (s *Server) acquireHTTPForRequest(start *pluginv1.ForwardRequestStart, cfg pluginconfig.Config, routes []*plusRoute) (*http.Client, func(), string, [sha256.Size]byte, error) {
	if route := selectedPlusRoute(routes); route != nil {
		return s.tp.AcquireRoute(start.GetAccountId(), start.GetAccountConcurrency(), cfg, route.route)
	}
	return s.tp.AcquireWithIdentity(start.GetAccountId(), start.GetAccountConcurrency(), start.GetProxyUrl())
}

// The host replaces Authorization with its OAuth token before Forward. This is
// a routing hint, not token authentication: OpenAI still validates the token.
// Missing, ambiguous, or non-Plus claims leave the original proxy policy intact.
func isPlusOAuth(header http.Header) bool {
	values := header.Values("Authorization")
	if len(values) != 1 || len(values[0]) > 64<<10 {
		return false
	}
	scheme, token, ok := strings.Cut(values[0], " ")
	if !ok || !strings.EqualFold(scheme, "Bearer") {
		return false
	}
	parts := strings.Split(strings.TrimSpace(token), ".")
	if len(parts) != 3 || parts[0] == "" || parts[2] == "" {
		return false
	}
	payload, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return false
	}
	claims, ok := uniqueClaimObject(payload)
	if !ok {
		return false
	}
	for _, name := range []string{"exp", "nbf"} {
		if raw, exists := claims[name]; exists {
			var timestamp int64
			if json.Unmarshal(raw, &timestamp) != nil || timestamp <= 0 ||
				(name == "exp" && timestamp <= time.Now().Unix()) ||
				(name == "nbf" && timestamp > time.Now().Unix()) {
				return false
			}
		}
	}
	auth, ok := uniqueClaimObject(claims["https://api.openai.com/auth"])
	if !ok || scopeString(auth["chatgpt_plan_type"]) != "plus" {
		return false
	}
	accounts := header.Values("Chatgpt-Account-Id")
	if len(accounts) > 1 {
		return false
	}
	if len(accounts) == 1 && strings.TrimSpace(accounts[0]) != "" &&
		strings.TrimSpace(accounts[0]) != scopeString(auth["chatgpt_account_id"]) {
		return false
	}
	return true
}

// Prefer thread selectors: the host can converge session_id per account while
// retaining distinct child threads. Never include per-turn IDs or cache keys
// when a stronger thread/session selector is available.
func plusSessionIdentity(header http.Header, body []byte) (string, string) {
	fields, _ := uniqueClaimObject(body)
	previous := strings.TrimSpace(scopeString(fields["previous_response_id"]))
	identity := sha256.New()
	found := false
	add := func(name, value string) {
		if value = strings.TrimSpace(value); value != "" {
			writeIdentityField(identity, name)
			writeIdentityField(identity, value)
			found = true
		}
	}
	add("header-thread", header.Get("Thread-Id"))
	add("header-turn-thread", scopeThreadID([]byte(header.Get("X-Codex-Turn-Metadata"))))
	for _, name := range []string{"client_metadata", "metadata"} {
		metadata, _ := uniqueClaimObject(fields[name])
		add(name+"-thread", scopeString(metadata["thread_id"]))
		add(name+"-embedded-thread", scopeThreadID(metadata["x-codex-turn-metadata"]))
	}
	if !found {
		for _, name := range []string{"Session-Id", "Session_id", "Conversation-Id", "Conversation_id", "X-Session-Affinity", "X-Session-Id", "X-OpenCode-Session", "X-Conversation-Id"} {
			add(name, header.Get(name))
		}
		for _, name := range []string{"session_id", "conversation_id"} {
			add("body-"+name, scopeString(fields[name]))
		}
	}
	if !found {
		add("prompt-cache-key", scopeString(fields["prompt_cache_key"]))
	}
	if !found {
		return "", previous
	}
	return base64.RawURLEncoding.EncodeToString(identity.Sum(nil)), previous
}

// Reject duplicate/case-aliased claim names instead of trusting JSON's last key.
func uniqueClaimObject(data []byte) (map[string]json.RawMessage, bool) {
	dec := json.NewDecoder(bytes.NewReader(data))
	opening, err := dec.Token()
	if err != nil || opening != json.Delim('{') {
		return nil, false
	}
	out := make(map[string]json.RawMessage)
	seen := make(map[string]bool)
	for dec.More() {
		key, err := dec.Token()
		if err != nil {
			return nil, false
		}
		name, ok := key.(string)
		if !ok || seen[strings.ToLower(name)] {
			return nil, false
		}
		seen[strings.ToLower(name)] = true
		var value json.RawMessage
		if dec.Decode(&value) != nil {
			return nil, false
		}
		out[name] = value
	}
	if closing, err := dec.Token(); err != nil || closing != json.Delim('}') {
		return nil, false
	}
	if _, err := dec.Token(); err != io.EOF {
		return nil, false
	}
	return out, true
}
