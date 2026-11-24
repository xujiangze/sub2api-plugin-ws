// Package pluspool schedules process-local, sticky proxy routes for pluspool
// requests. Share one Router across accounts and pools to balance their combined
// load; requests on other proxy paths are not counted. Bindings do not survive a
// process restart.
//
// A session normally stays on its node. It moves, and its egress IP may change,
// when its node fails before a request is sent, is removed from the pool, or
// has failed repeatedly and is cooling down. Bookkeeping never fails a request:
// at capacity the least recently used idle binding is evicted, and when every
// binding is active the request is served without registering its session.
package pluspool

import (
	"container/heap"
	"container/list"
	"crypto/rand"
	"crypto/sha256"
	"errors"
	"net/url"
	"slices"
	"strings"
	"sync"
	"time"
)

// ErrInvalidPool reports a missing pool identity or an unusable proxy URL list.
var ErrInvalidPool = errors.New("pluspool: invalid pool")

// AnonymousPartition is the connection partition shared by routes that have
// no stable session, so their idle connections share one bounded bucket.
const AnonymousPartition = "anonymous"

// A route leaves a cooling node only after this many consecutive failures, so
// one transient failure does not move every session bound to the node. New
// routes avoid a cooling node after its first failure.
const migrateAfterFailures = 2

// Options controls the lifetime and size of a Router's process-local bindings.
type Options struct {
	// IdleTTL defaults to 24 hours when nonpositive. Time starts at release.
	IdleTTL time.Duration
	// MaxBindings defaults to 65536 when nonpositive. It independently caps
	// session bindings, stable-session aliases, and retained response aliases.
	// Requests without a stable session never take a binding slot.
	MaxBindings int
	// FailureCooldown defaults to 15 seconds when nonpositive. It doubles with
	// each consecutive failure of a node, up to MaxFailureCooldown, which
	// defaults to 5 minutes.
	FailureCooldown    time.Duration
	MaxFailureCooldown time.Duration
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
	cooldown      time.Duration
	maxCooldown   time.Duration
	now           func() time.Time
	cursor        int
	lastSweep     time.Time
}

// Only fixed-size digests of caller-provided identifiers are retained, including
// arbitrarily long session secrets. Raw proxy URLs are needed for exact identity.
type lookupKey struct {
	accountID int64
	digest    [sha256.Size]byte
}

// A binding is one route partition: a session or a response chain. Bindings
// without a stable session are not counted; they live only through their active
// leases and response aliases. A binding's node may be stale after the node was
// forgotten; resolveLocked replaces it before use.
type binding struct {
	node      *node
	accountID int64
	key       string
	partition string
	active    int
	counted   bool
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

// idleQueue holds only counted bindings without active leases, oldest idle time
// first. Unlike an append-only expiry log, it cannot accumulate entries on reuse.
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

// Nodes are shared by every pool and account using the exact same proxy URL.
type node struct {
	url           string
	active        int
	bound         int
	failures      int
	cooldownUntil time.Time
}

func (n *node) coolingDown(now time.Time) bool { return now.Before(n.cooldownUntil) }

// Lease represents one request. It counts against one node at a time and keeps
// its pool snapshot so a failed node can be replaced within the same request.
// Its methods, including Release and BindResponse, are safe for concurrent use.
type Lease struct {
	router   *Router
	binding  *binding
	node     *node
	urls     []string
	tried    map[string]struct{}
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
	if options.FailureCooldown <= 0 {
		options.FailureCooldown = 15 * time.Second
	}
	if options.MaxFailureCooldown <= 0 {
		options.MaxFailureCooldown = 5 * time.Minute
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
		cooldown:    options.FailureCooldown,
		maxCooldown: max(options.FailureCooldown, options.MaxFailureCooldown),
		now:         options.Now,
	}
}

// Acquire selects an exact, credential-sensitive proxy URL for one request.
// Sessions and response IDs are scoped to accountID, not to a config snapshot or
// access token. A known, unambiguous previous response wins over the session,
// because it names the route whose connection produced that response; the
// session is then attached to that route. Unknown or ambiguous previous
// responses are ignored. Without either identifier a fresh route is created
// that holds no binding slot. A route whose node left the pool, or is cooling
// down while a healthy node exists, moves to the least-busy node.
func (r *Router) Acquire(accountID int64, poolID string, proxyURLs []string, sessionKey, previousResponseID string) (*Lease, error) {
	urls, err := validatePool(poolID, proxyURLs)
	if err != nil {
		return nil, err
	}
	hasSession := strings.TrimSpace(sessionKey) != ""
	session := lookupKey{accountID: accountID, digest: sha256.Sum256([]byte(sessionKey))}

	r.mu.Lock()
	defer r.mu.Unlock()
	now := r.now()
	r.pruneLocked(now)
	var b *binding
	if validResponseID(previousResponseID) {
		key := lookupKey{accountID: accountID, digest: sha256.Sum256([]byte(previousResponseID))}
		if alias := r.responses[key]; alias != nil && !alias.conflicted {
			b = alias.binding
		}
	}
	if b == nil && hasSession {
		b = r.sessions[session]
	}
	if b != nil {
		r.resolveLocked(b)
	}
	switch {
	case b == nil:
		key := rand.Text()
		partition := key
		if !hasSession {
			partition = AnonymousPartition
		}
		b = &binding{node: r.pickLocked(urls, nil, now), accountID: accountID, key: key, partition: partition, idleIndex: -1}
	case !slices.Contains(urls, b.node.url):
		r.moveLocked(b, r.pickLocked(urls, nil, now), now)
	case b.node.coolingDown(now) && b.node.failures >= migrateAfterFailures:
		if next := r.pickLocked(urls, nil, now); !next.coolingDown(now) {
			r.moveLocked(b, next, now)
		}
	}
	// Mark the route active before attaching a session, so that capacity
	// eviction can never remove the route this request is about to use.
	if b.idleIndex >= 0 {
		heap.Remove(&r.idle, b.idleIndex)
	}
	b.active++
	b.node.active++
	if hasSession && r.sessions[session] != b {
		r.attachSessionLocked(session, b, now)
	}
	return &Lease{router: r, binding: b, node: b.node, urls: urls, tried: map[string]struct{}{b.node.url: {}}}, nil
}

func validatePool(poolID string, proxyURLs []string) ([]string, error) {
	if strings.TrimSpace(poolID) == "" || len(proxyURLs) == 0 {
		return nil, ErrInvalidPool
	}
	urls := make([]string, 0, len(proxyURLs))
	for _, rawURL := range proxyURLs {
		parsed, err := url.Parse(rawURL)
		if err != nil || strings.TrimSpace(rawURL) != rawURL || parsed.Scheme == "" || parsed.Hostname() == "" {
			return nil, ErrInvalidPool
		}
		if !slices.Contains(urls, rawURL) {
			urls = append(urls, rawURL)
		}
	}
	return urls, nil
}

// pickLocked returns the least-busy healthy node: fewest active requests, then
// fewest bound sessions, then rotation. Cooling nodes are used only when no
// healthy candidate remains, earliest recovery first. It returns nil only when
// exclude covers every URL.
func (r *Router) pickLocked(urls []string, exclude map[string]struct{}, now time.Time) *node {
	best := -1
	var bestNode *node
	for offset := range urls {
		i := (r.cursor + offset) % len(urls)
		if _, skip := exclude[urls[i]]; skip {
			continue
		}
		n := r.nodes[urls[i]]
		if n == nil {
			n = &node{url: urls[i]}
		}
		if best < 0 || preferNode(n, bestNode, now) {
			best, bestNode = i, n
		}
	}
	if best < 0 {
		return nil
	}
	r.cursor = (best + 1) % len(urls)
	if n := r.nodes[urls[best]]; n != nil {
		return n
	}
	r.nodes[urls[best]] = bestNode
	return bestNode
}

// resolveLocked points b at the current node object for its URL. A node is
// forgotten when nothing references it, which can leave a binding without a
// session holding a stale object; counting load or failures on that object
// would hide them from selection.
func (r *Router) resolveLocked(b *binding) {
	if current := r.nodes[b.node.url]; current != nil {
		b.node = current
		return
	}
	stale := b.node
	b.node = &node{url: stale.url, bound: stale.bound}
	r.nodes[stale.url] = b.node
}

func preferNode(a, b *node, now time.Time) bool {
	if aCooling, bCooling := a.coolingDown(now), b.coolingDown(now); aCooling != bCooling {
		return !aCooling
	} else if aCooling {
		return a.cooldownUntil.Before(b.cooldownUntil)
	}
	if a.active != b.active {
		return a.active < b.active
	}
	return a.bound < b.bound
}

// moveLocked points future requests of b at next. Active leases keep counting
// against the node they started on.
func (r *Router) moveLocked(b *binding, next *node, now time.Time) {
	if b.node == next {
		return
	}
	previous := b.node
	if b.counted {
		previous.bound--
		next.bound++
	}
	b.node = next
	r.dropIdleNodeLocked(previous, now)
}

// attachSessionLocked points a stable session at b. A route takes a binding
// slot when its first session attaches. At capacity the least recently used
// idle binding is evicted; if every binding is active the session stays
// unattached and only this request uses b.
func (r *Router) attachSessionLocked(session lookupKey, b *binding, now time.Time) {
	previous := r.sessions[session]
	for {
		needBinding, needSession := 0, 0
		if !b.counted {
			needBinding = 1
		}
		if previous == nil {
			needSession = 1
		}
		if r.bindingCount+needBinding <= r.maxBindings && len(r.sessions)+needSession <= r.maxBindings {
			break
		}
		if len(r.idle) == 0 {
			return
		}
		victim := heap.Pop(&r.idle).(*binding)
		r.removeLocked(victim, now)
		if victim == previous {
			previous = nil
		}
	}
	if !b.counted {
		b.counted = true
		r.bindingCount++
		b.node.bound++
	}
	if previous != nil {
		previous.sessions = slices.DeleteFunc(previous.sessions, func(key lookupKey) bool { return key == session })
	}
	r.sessions[session] = b
	b.sessions = append(b.sessions, session)
}

// ProxyURL returns the exact URL, including any credentials, of the node this
// request currently uses. Failover may change it.
func (l *Lease) ProxyURL() string {
	l.router.mu.Lock()
	defer l.router.mu.Unlock()
	return l.node.url
}

// RouteKey returns the canonical opaque route partition key. It is identical
// across turns, node moves, and all stable-session/response aliases of this
// route, and contains no input session, response, or proxy secrets.
func (l *Lease) RouteKey() string { return l.binding.key }

// PartitionKey returns the key for connection pooling: the route key for a
// route created with a stable session, otherwise AnonymousPartition. It never
// changes during a route's life.
func (l *Lease) PartitionKey() string { return l.binding.partition }

// CanFailover reports whether the lease's pool snapshot has an untried node.
func (l *Lease) CanFailover() bool {
	l.router.mu.Lock()
	defer l.router.mu.Unlock()
	if l.released {
		return false
	}
	for _, rawURL := range l.urls {
		if _, tried := l.tried[rawURL]; !tried {
			return true
		}
	}
	return false
}

// Failover records that the lease's node failed before any request bytes were
// sent, cools the node down, and moves the lease to an untried node: the route's
// current node when a concurrent request already moved it to a healthy one,
// otherwise the least-busy candidate. The route follows unless it already sits
// on a healthy node. It returns false when every node has been tried.
func (l *Lease) Failover() bool {
	r := l.router
	r.mu.Lock()
	defer r.mu.Unlock()
	if l.released {
		return false
	}
	now := r.now()
	r.failedLocked(l.node, now)
	b := l.binding
	if !b.removed {
		r.resolveLocked(b)
	}
	next := b.node
	if _, tried := l.tried[next.url]; tried || next.coolingDown(now) || !slices.Contains(l.urls, next.url) {
		next = r.pickLocked(l.urls, l.tried, now)
	}
	if next == nil {
		return false
	}
	l.node.active--
	next.active++
	l.node = next
	l.tried[next.url] = struct{}{}
	if !b.removed && b.node.coolingDown(now) {
		r.moveLocked(b, next, now)
	}
	return true
}

// RecordFailure cools the lease's node down after it failed before any request
// bytes were sent, without moving the request. Use it when no failover follows.
func (l *Lease) RecordFailure() {
	r := l.router
	r.mu.Lock()
	defer r.mu.Unlock()
	if !l.released {
		r.failedLocked(l.node, r.now())
	}
}

func (r *Router) failedLocked(n *node, now time.Time) {
	n.failures++
	n.cooldownUntil = now.Add(r.cooldownFor(n.failures))
}

func (r *Router) cooldownFor(failures int) time.Duration {
	cooldown := r.cooldown
	for ; failures > 1 && cooldown < r.maxCooldown; failures-- {
		cooldown *= 2
	}
	return min(cooldown, r.maxCooldown)
}

// NodeReachable records that the lease's node carried request bytes, clearing
// the node's failure history and cooldown.
func (l *Lease) NodeReachable() {
	l.router.mu.Lock()
	defer l.router.mu.Unlock()
	l.node.failures = 0
	l.node.cooldownUntil = time.Time{}
}

// BindResponse associates a nonblank response ID of at most 1024 bytes with this
// route. The newest mappings are retained in a separately bounded index. A
// collision across routes makes the alias ambiguous, and later requests ignore
// it. Calls after Release are allowed while the route is unexpired, but do not
// extend its TTL or resurrect an expired route.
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
	now := r.now()
	l.node.active--
	b := l.binding
	b.active--
	b.idleSince = now
	if b.active == 0 && b.counted && !b.removed {
		heap.Push(&r.idle, b)
	}
	r.dropIdleNodeLocked(l.node, now)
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
			break
		}
		heap.Pop(&r.idle)
		r.removeLocked(b, now)
	}
	// A node that failed after its last use stays only while cooling down; sweep
	// such nodes occasionally, since a removed node may never be touched again.
	if now.Sub(r.lastSweep) >= time.Minute {
		r.lastSweep = now
		for _, n := range r.nodes {
			r.dropIdleNodeLocked(n, now)
		}
	}
}

// removeLocked expires or evicts an idle counted binding with all its aliases.
func (r *Router) removeLocked(b *binding, now time.Time) {
	for _, session := range b.sessions {
		delete(r.sessions, session)
	}
	b.sessions = nil
	for b.responses.Len() > 0 {
		r.forgetResponseLocked(b.responses.Front().Value.(*responseAlias))
	}
	b.removed = true
	if b.counted {
		b.counted = false
		r.bindingCount--
		b.node.bound--
	}
	r.dropIdleNodeLocked(b.node, now)
}

// dropIdleNodeLocked forgets an unused node, but keeps a cooling node's failure
// history so repeated failures keep backing off.
func (r *Router) dropIdleNodeLocked(n *node, now time.Time) {
	if n.active == 0 && n.bound == 0 && !n.coolingDown(now) && r.nodes[n.url] == n {
		delete(r.nodes, n.url)
	}
}
