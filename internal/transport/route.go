package transport

import (
	"crypto/sha256"
	"encoding/hex"
	"net/url"
	"strings"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

// Route is a request-local, explicit proxy and session selection. Its zero value
// selects direct egress with an empty session. It never consults pool proxy mode.
// Construct it once and reuse it, together with the request's config snapshot,
// across WebSocket dialing and HTTP fallback.
//
// Proxy credentials and the session key are represented only by digests in pool
// keys. The parsed proxy is private; ProxyURL returns a copy for egress probes.
type Route struct {
	proxyURL        *url.URL
	proxyIdentity   [sha256.Size]byte
	sessionIdentity [sha256.Size]byte
	key             string
}

// NewRoute validates an explicit proxy URL. An empty URL means direct egress;
// sessionKey is hashed as-is and is never included in pool keys or diagnostics.
func NewRoute(proxyURL, sessionKey string) (Route, error) {
	var parsed *url.URL
	if strings.TrimSpace(proxyURL) != "" {
		var err error
		parsed, err = pluginconfig.ParseProxyURL(proxyURL)
		if err != nil {
			return Route{}, err
		}
	}
	identity := sha256.Sum256([]byte("direct"))
	if parsed != nil {
		identity = sha256.Sum256([]byte(parsed.String()))
	}
	r := Route{
		proxyURL:        parsed,
		proxyIdentity:   identity,
		sessionIdentity: sha256.Sum256([]byte(sessionKey)),
	}
	r.key = routeKey(r.proxyIdentity, r.sessionIdentity)
	return r, nil
}

// ProxyURL returns an independent URL copy, including credentials, or nil for
// direct egress. It is suitable for probing the actual selected route's timezone.
func (r Route) ProxyURL() *url.URL {
	if r.proxyURL == nil {
		return nil
	}
	proxy := *r.proxyURL
	return &proxy
}

// Identity is the SHA-256 digest of the full parsed proxy URL, including userinfo,
// or of "direct". It describes egress, independently of the session identity.
func (r Route) Identity() [sha256.Size]byte {
	if r.key == "" {
		return sha256.Sum256([]byte("direct"))
	}
	return r.proxyIdentity
}

// SessionIdentity returns the digest of the stable, caller-provided session key.
func (r Route) SessionIdentity() [sha256.Size]byte {
	if r.key == "" {
		return sha256.Sum256(nil)
	}
	return r.sessionIdentity
}

// Key is an opaque, credential-aware proxy-and-session partition key.
func (r Route) Key() string {
	if r.key == "" {
		return routeKey(r.Identity(), r.SessionIdentity())
	}
	return r.key
}

// String and GoString keep accidental formatted diagnostics credential-free.
func (r Route) String() string   { return r.Key() }
func (r Route) GoString() string { return "transport.Route(" + r.Key() + ")" }

func routeKey(proxy, session [sha256.Size]byte) string {
	var identities [2 * sha256.Size]byte
	copy(identities[:], proxy[:])
	copy(identities[sha256.Size:], session[:])
	digest := sha256.Sum256(identities[:])
	return "route:" + hex.EncodeToString(digest[:])
}
