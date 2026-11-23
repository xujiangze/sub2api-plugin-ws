// Package pluspool schedules process-local, sticky proxy routes for pluspool
// requests. Share one Router across accounts and pools to balance their combined
// load; requests on other proxy paths are not counted. Bindings do not survive a
// process restart. Only bindings idle for longer than IdleTTL and without active
// leases expire; capacity pressure never evicts a live or unexpired route.
package pluspool

import (
	"container/heap"
	"container/list"
	"crypto/rand"
	"crypto/sha256"
	"errors"
	"net/url"
	"strings"
	"sync"
	"time"
)

// ErrCapacity means all route or stable-session slots are still live or within
// their idle TTL. Existing bindings remain usable at capacity.
var ErrCapacity = errors.New("pluspool: binding capacity reached")

// ErrInvalidPool reports a missing pool identity or an unusable proxy URL list.
var ErrInvalidPool = errors.New("pluspool: invalid pool")

// ErrBindingUnavailable prevents migrating a session after its pool assignment
// or its exact proxy URL (including credentials) changes.
var ErrBindingUnavailable = errors.New("pluspool: bound proxy unavailable")

// ErrUnknownPrevious means no retained response alias or already-known stable
// session can recover a route. The caller can preserve its original proxy path
// instead of inventing a migration onto a new pluspool node.
var ErrUnknownPrevious = errors.New("pluspool: unknown previous response")

// ErrBindingConflict means the stable session and previous response identify
// different routes, or the response ID was bound by multiple routes.
var ErrBindingConflict = errors.New("pluspool: conflicting route bindings")

// Options controls the lifetime and size of a Router's process-local bindings.
type Options struct {
	// IdleTTL defaults to 24 hours when nonpositive. Time starts at release.
	IdleTTL time.Duration
	// MaxBindings defaults to 65536 when nonpositive. It independently caps
	// canonical routes, stable-session aliases, and retained response aliases.
	// Only response aliases may be evicted before their route's idle TTL;
	// the newest BindResponse mappings are retained.
	MaxBindings int
	// Now defaults to time.Now. Calls are serialized by the Router.
	Now func() time.Time
}

// Router atomically assigns proxies and counts only its acquired active leases.
// Use New to construct a Router. Its methods are safe for concurrent use.
type Router struct {
	mu            sync.Mutex
	nodes         map[string]*node
	sessions      map[lookupKey]*binding
	responses     map[lookupKey]*responseAlias
	responseOrder list.List
	idle          idleQueue
	bindingCount  int
	ttl           time.Duration
	maxBindings   int
	now           func() time.Time
	cursor        int
}

// Only fixed-size digests of caller-provided identifiers are retained, including
// arbitrarily long session secrets. Raw proxy URLs are needed for exact identity.
type lookupKey struct {
	accountID int64
	digest    [sha256.Size]byte
}

type binding struct {
	node      *node
	pool      [sha256.Size]byte
	accountID int64
	key       string
	active    int
	sessions  []lookupKey
	responses list.List
	idleSince time.Time
	idleIndex int
	removed   bool
}

type responseAlias struct {
	key          lookupKey
	binding      *binding
	order        *list.Element
	bindingOrder *list.Element
	conflicted   bool
}

// idleQueue holds only bindings without active leases, oldest idle time first.
// Unlike an append-only expiry log, it cannot accumulate entries on reuse.
type idleQueue []*binding

func (q idleQueue) Len() int           { return len(q) }
func (q idleQueue) Less(i, j int) bool { return q[i].idleSince.Before(q[j].idleSince) }
func (q idleQueue) Swap(i, j int) {
	q[i], q[j] = q[j], q[i]
	q[i].idleIndex, q[j].idleIndex = i, j
}
func (q *idleQueue) Push(value any) {
	b := value.(*binding)
	b.idleIndex = len(*q)
	*q = append(*q, b)
}
func (q *idleQueue) Pop() any {
	last := len(*q) - 1
	b := (*q)[last]
	(*q)[last] = nil
	*q = (*q)[:last]
	b.idleIndex = -1
	return b
}

type node struct {
	url    string
	active int
	bound  int
}

// Lease represents one request on an immutable proxy and route partition.
// Its methods, including Release and BindResponse, are safe for concurrent use.
type Lease struct {
	router   *Router
	binding  *binding
	released bool
}

// New returns an independent, process-local scheduler.
func New(options Options) *Router {
	if options.IdleTTL <= 0 {
		options.IdleTTL = 24 * time.Hour
	}
	if options.MaxBindings <= 0 {
		options.MaxBindings = 65536
	}
	if options.Now == nil {
		options.Now = time.Now
	}
	return &Router{
		nodes:       make(map[string]*node),
		sessions:    make(map[lookupKey]*binding),
		responses:   make(map[lookupKey]*responseAlias),
		ttl:         options.IdleTTL,
		maxBindings: options.MaxBindings,
		now:         options.Now,
	}
}

// Acquire selects an exact, credential-sensitive proxy URL for one request.
// Sessions and response IDs are scoped to accountID, not to a config snapshot or
// access token. Known response IDs recover the same canonical route even when a
// stable session is absent or newly supplied. Conflicting bindings fail closed.
// Unknown response IDs may use an already-known stable session; otherwise they
// return ErrUnknownPrevious even if a new session string was supplied. With
// neither identifier a fresh anonymous route is created.
func (r *Router) Acquire(accountID int64, poolID string, proxyURLs []string, sessionKey, previousResponseID string) (*Lease, error) {
	urls, allowed, err := validatePool(poolID, proxyURLs)
	if err != nil {
		return nil, err
	}
	pool := sha256.Sum256([]byte(poolID))
	hasSession := strings.TrimSpace(sessionKey) != ""
	hasPrevious := strings.TrimSpace(previousResponseID) != ""
	session := lookupKey{accountID: accountID, digest: sha256.Sum256([]byte(sessionKey))}

	r.mu.Lock()
	defer r.mu.Unlock()
	r.pruneLocked(r.now())
	var stable, previous *binding
	if hasSession {
		stable = r.sessions[session]
	}
	if validResponseID(previousResponseID) {
		key := lookupKey{accountID: accountID, digest: sha256.Sum256([]byte(previousResponseID))}
		if alias := r.responses[key]; alias != nil {
			if alias.conflicted {
				return nil, ErrBindingConflict
			}
			previous = alias.binding
		}
	}
	if stable != nil && previous != nil && stable != previous {
		return nil, ErrBindingConflict
	}
	b := stable
	if b == nil {
		b = previous
	}
	if b != nil {
		if _, ok := allowed[b.node.url]; !ok || b.pool != pool {
			return nil, ErrBindingUnavailable
		}
		if hasSession && stable == nil {
			if len(r.sessions) >= r.maxBindings {
				return nil, ErrCapacity
			}
			r.sessions[session] = b
			b.sessions = append(b.sessions, session)
		}
		if b.idleIndex >= 0 {
			heap.Remove(&r.idle, b.idleIndex)
		}
		b.active++
		b.node.active++
		return &Lease{router: r, binding: b}, nil
	}
	if hasPrevious {
		return nil, ErrUnknownPrevious
	}
	if r.bindingCount >= r.maxBindings || (hasSession && len(r.sessions) >= r.maxBindings) {
		return nil, ErrCapacity
	}

	selectedIndex := 0
	bestActive, bestBound := int(^uint(0)>>1), int(^uint(0)>>1)
	for offset := range urls {
		i := (r.cursor + offset) % len(urls)
		active, bound := 0, 0
		if n := r.nodes[urls[i]]; n != nil {
			active, bound = n.active, n.bound
		}
		if active < bestActive || (active == bestActive && bound < bestBound) {
			selectedIndex, bestActive, bestBound = i, active, bound
		}
	}
	r.cursor = (selectedIndex + 1) % len(urls)
	rawURL := urls[selectedIndex]
	selected := r.nodes[rawURL]
	if selected == nil {
		selected = &node{url: rawURL}
		r.nodes[rawURL] = selected
	}
	selected.active++
	selected.bound++
	b = &binding{node: selected, pool: pool, accountID: accountID, key: rand.Text(), active: 1, idleIndex: -1}
	r.bindingCount++
	if hasSession {
		r.sessions[session] = b
		b.sessions = append(b.sessions, session)
	}
	return &Lease{router: r, binding: b}, nil
}

func validatePool(poolID string, proxyURLs []string) ([]string, map[string]struct{}, error) {
	if strings.TrimSpace(poolID) == "" || len(proxyURLs) == 0 {
		return nil, nil, ErrInvalidPool
	}
	urls := make([]string, 0, len(proxyURLs))
	allowed := make(map[string]struct{}, len(proxyURLs))
	for _, rawURL := range proxyURLs {
		parsed, err := url.Parse(rawURL)
		if err != nil || strings.TrimSpace(rawURL) != rawURL || parsed.Scheme == "" || parsed.Hostname() == "" {
			return nil, nil, ErrInvalidPool
		}
		if _, duplicate := allowed[rawURL]; !duplicate {
			allowed[rawURL] = struct{}{}
			urls = append(urls, rawURL)
		}
	}
	return urls, allowed, nil
}

// ProxyURL returns the exact configured URL, including any credentials.
func (l *Lease) ProxyURL() string { return l.binding.node.url }

// SessionKey returns the canonical opaque route partition key. It is identical
// across turns and all stable-session/response aliases of this route, including
// anonymous chains, and contains no input session, response, or proxy secrets.
func (l *Lease) SessionKey() string { return l.binding.key }

// BindResponse associates a nonblank response ID of at most 1024 bytes with this
// route. The newest mappings are retained in a separately bounded index. A
// collision across routes makes the alias ambiguous: subsequent use fails closed
// rather than choosing either route. Calls after Release are allowed while the
// binding is unexpired, but do not extend its TTL or resurrect an expired route.
func (l *Lease) BindResponse(id string) {
	if !validResponseID(id) {
		return
	}
	r := l.router
	r.mu.Lock()
	defer r.mu.Unlock()
	r.pruneLocked(r.now())
	b := l.binding
	if b.removed {
		return
	}
	key := lookupKey{accountID: b.accountID, digest: sha256.Sum256([]byte(id))}
	if alias := r.responses[key]; alias != nil {
		if alias.binding != b {
			alias.conflicted = true
		}
		r.responseOrder.MoveToBack(alias.order)
		return
	}
	if len(r.responses) >= r.maxBindings {
		r.forgetResponseLocked(r.responseOrder.Front().Value.(*responseAlias))
	}
	alias := &responseAlias{key: key, binding: b}
	alias.order = r.responseOrder.PushBack(alias)
	r.responses[key] = alias
	alias.bindingOrder = b.responses.PushBack(alias)
}

func validResponseID(id string) bool {
	return len(id) <= 1024 && strings.TrimSpace(id) != ""
}

// Release stops counting the request and updates its route's idle timestamp.
// Repeated calls have no effect, including on idle TTL.
func (l *Lease) Release() {
	r := l.router
	r.mu.Lock()
	defer r.mu.Unlock()
	if l.released {
		return
	}
	l.released = true
	l.binding.node.active--
	l.binding.active--
	l.binding.idleSince = r.now()
	if l.binding.active == 0 {
		heap.Push(&r.idle, l.binding)
	}
}

func (r *Router) forgetResponseLocked(alias *responseAlias) {
	delete(r.responses, alias.key)
	alias.binding.responses.Remove(alias.bindingOrder)
	r.responseOrder.Remove(alias.order)
}

func (r *Router) pruneLocked(now time.Time) {
	for len(r.idle) > 0 {
		b := r.idle[0]
		if now.Sub(b.idleSince) <= r.ttl {
			return
		}
		heap.Pop(&r.idle)
		for _, session := range b.sessions {
			delete(r.sessions, session)
		}
		for b.responses.Len() > 0 {
			r.forgetResponseLocked(b.responses.Front().Value.(*responseAlias))
		}
		b.sessions = nil
		b.removed = true
		r.bindingCount--
		b.node.bound--
		if b.node.bound == 0 && b.node.active == 0 {
			delete(r.nodes, b.node.url)
		}
	}
}
