package pluginserver

import (
	"bytes"
	"context"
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
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

// 每次转发最多尝试的 Plus 池节点数（含首个节点）。
const maxPlusNodeAttempts = 3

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
	if err != nil {
		return nil, err
	}
	route, err := transport.NewRoute(lease.ProxyURL(), lease.PartitionKey())
	if err != nil {
		lease.Release()
		return nil, errors.New("Plus 代理池出口无效")
	}
	return &plusRoute{lease: lease, route: route}, nil
}

// failover moves the request to another pool node after its node failed before
// any request bytes were sent. It reports false when no untried node remains.
func (r *plusRoute) failover() bool {
	if !r.lease.Failover() {
		return false
	}
	route, err := transport.NewRoute(r.lease.ProxyURL(), r.lease.PartitionKey())
	if err != nil {
		return false
	}
	r.route = route
	return true
}

func routeKey(route *plusRoute) string {
	if route == nil {
		return ""
	}
	return route.lease.RouteKey()
}

func requestProxy(cfg pluginconfig.Config, start *pluginv1.ForwardRequestStart, route *plusRoute) (*url.URL, string, error) {
	if route != nil {
		return route.route.ProxyURL(), route.route.Key(), nil
	}
	return cfg.ResolveProxy(start.GetProxyUrl())
}

func (s *Server) acquireHTTPForRequest(start *pluginv1.ForwardRequestStart, cfg pluginconfig.Config, route *plusRoute) (*http.Client, func(), string, [sha256.Size]byte, error) {
	if route != nil {
		return s.tp.AcquireRoute(start.GetAccountId(), start.GetAccountConcurrency(), cfg, route.route)
	}
	return s.tp.AcquireWithIdentity(start.GetAccountId(), start.GetAccountConcurrency(), start.GetProxyUrl())
}

// plusNodeFailed reports a WebSocket handshake that never reached the upstream:
// the proxy or network path failed. Upstream rejections and canceled requests
// say nothing about the node.
func plusNodeFailed(ctx context.Context, err error) bool {
	var dialErr *wsbridge.DialError
	return ctx.Err() == nil && errors.As(err, &dialErr) && dialErr.EgressFailure()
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
	claims, ok := uniqueJSONObject(payload)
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
	auth, ok := uniqueJSONObject(claims["https://api.openai.com/auth"])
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

// plusSessionIdentity keys the egress binding by the first stable identifier in
// priority order: a child thread in the body, then the header thread, then
// session/conversation IDs, then prompt_cache_key. The host can converge
// session_id per account while keeping child threads distinct. Using a single
// value keeps the key stable when a request carries more or fewer of the other
// fields; WebSocket connection isolation still compares every field. Per-turn
// IDs are never used.
func plusSessionIdentity(header http.Header, body []byte) (string, string) {
	fields, _ := uniqueJSONObject(body)
	previous := strings.TrimSpace(scopeString(fields["previous_response_id"]))
	var candidates []string
	for _, name := range []string{"client_metadata", "metadata"} {
		metadata, _ := uniqueJSONObject(fields[name])
		candidates = append(candidates, scopeString(metadata["thread_id"]), scopeThreadID(metadata["x-codex-turn-metadata"]))
	}
	candidates = append(candidates, scopeThreadID([]byte(header.Get("X-Codex-Turn-Metadata"))), header.Get("Thread-Id"))
	for _, name := range []string{"Session-Id", "Session_id", "Conversation-Id", "Conversation_id", "X-Session-Affinity", "X-Session-Id", "X-OpenCode-Session", "X-Conversation-Id"} {
		candidates = append(candidates, header.Get(name))
	}
	candidates = append(candidates, scopeString(fields["session_id"]), scopeString(fields["conversation_id"]), scopeString(fields["prompt_cache_key"]))
	for _, candidate := range candidates {
		if candidate = strings.TrimSpace(candidate); candidate != "" {
			digest := sha256.Sum256([]byte(candidate))
			return base64.RawURLEncoding.EncodeToString(digest[:]), previous
		}
	}
	return "", previous
}

// Reject duplicate/case-aliased names instead of trusting JSON's last key.
func uniqueJSONObject(data []byte) (map[string]json.RawMessage, bool) {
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
