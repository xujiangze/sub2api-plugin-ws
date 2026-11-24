package pluspool_test

import (
	"errors"
	"fmt"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluspool"
)

const (
	proxyA        = "http://user:secret-a@proxy-a.example:8080"
	proxyB        = "http://user:secret-b@proxy-b.example:8080"
	proxyC        = "socks5://user:secret-c@proxy-c.example:1080"
	proxyAChanged = "http://user:new-secret@proxy-a.example:8080"
)

func acquire(t *testing.T, r *pluspool.Router, accountID int64, poolID string, urls []string, session, previous string) *pluspool.Lease {
	t.Helper()
	lease, err := r.Acquire(accountID, poolID, urls, session, previous)
	if err != nil {
		t.Fatalf("Acquire failed: %v", err)
	}
	if lease == nil {
		t.Fatal("Acquire returned a nil lease without an error")
	}
	t.Cleanup(lease.Release)
	return lease
}

func requireProxy(t *testing.T, lease *pluspool.Lease, want string) {
	t.Helper()
	if got := lease.ProxyURL(); got != want {
		t.Errorf("selected proxy %q, want %q", got, want)
	}
}

// selected reports the node a released, sessionless request would use now.
func selected(t *testing.T, r *pluspool.Router, urls ...string) string {
	t.Helper()
	lease, err := r.Acquire(1, "pool", urls, "", "")
	if err != nil {
		t.Fatalf("Acquire failed: %v", err)
	}
	defer lease.Release()
	return lease.ProxyURL()
}

// fail records a pre-send failure of a single-node request on url.
func fail(t *testing.T, r *pluspool.Router, url string) {
	t.Helper()
	lease, err := r.Acquire(1, "pool", []string{url}, "", "")
	if err != nil {
		t.Fatalf("Acquire failed: %v", err)
	}
	if lease.Failover() {
		t.Fatal("a single-node pool reported a failover candidate")
	}
	lease.Release()
}

func TestConcurrentSameSessionCreatesOneAtomicBinding(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	const workers = 96
	type result struct {
		lease *pluspool.Lease
		err   error
	}
	start := make(chan struct{})
	results := make(chan result, workers)
	for range workers {
		go func() {
			<-start
			lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB, proxyC}, "same-session", "")
			results <- result{lease, err}
		}()
	}
	close(start)
	var leases []*pluspool.Lease
	var key string
	for range workers {
		result := <-results
		if result.err != nil || result.lease == nil {
			t.Fatalf("concurrent same-session acquisition failed: %v", result.err)
		}
		lease := result.lease
		t.Cleanup(lease.Release)
		leases = append(leases, lease)
		if key == "" {
			key = lease.RouteKey()
		}
		requireProxy(t, lease, proxyA)
		if lease.RouteKey() != key {
			t.Fatal("concurrent acquisitions created different canonical bindings")
		}
	}
	var released sync.WaitGroup
	for _, lease := range leases {
		released.Go(func() {
			lease.Release()
			lease.Release()
		})
	}
	released.Wait()
	same := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "same-session", "")
	if same.RouteKey() != key {
		t.Fatal("concurrent releases replaced the sticky binding")
	}
}

func TestConcurrentBindingReleaseAndReadsAreSafe(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
	key := first.RouteKey()
	const workers = 96
	var group sync.WaitGroup
	for i := range workers {
		group.Go(func() {
			first.BindResponse(fmt.Sprintf("response-%d", i))
			first.Release()
			if first.RouteKey() != key || first.ProxyURL() != proxyA {
				t.Error("lease route changed during concurrent operations")
			}
		})
	}
	group.Wait()
	for i := range workers {
		alias := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", fmt.Sprintf("response-%d", i))
		if alias.RouteKey() != key {
			t.Fatal("concurrently bound response changed the route partition")
		}
		alias.Release()
	}
	acquire(t, r, 2, "other-pool", []string{proxyB}, "busy", "")
	requireProxy(t, acquire(t, r, 2, "other-pool", []string{proxyB, proxyA}, "new", ""), proxyA)
}

func TestConcurrentFailoverAcquireAndReleaseAreSafe(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	var group sync.WaitGroup
	for i := range 96 {
		group.Go(func() {
			lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB, proxyC}, fmt.Sprintf("session-%d", i%4), "")
			if err != nil {
				t.Error(err)
				return
			}
			if i%3 == 0 {
				lease.Failover()
			}
			if i%5 == 0 {
				lease.NodeReachable()
			}
			lease.BindResponse(fmt.Sprintf("response-%d", i))
			_, _ = lease.ProxyURL(), lease.CanFailover()
			lease.Release()
		})
	}
	group.Wait()
	for i := range 4 {
		acquire(t, r, 1, "pool", []string{proxyA, proxyB, proxyC}, fmt.Sprintf("session-%d", i), "")
	}
}

func TestSessionsAndResponsesAreAccountScoped(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "same-session", "")
	first.BindResponse("same-response")
	second := acquire(t, r, 2, "pool", []string{proxyA, proxyB}, "same-session", "")
	requireProxy(t, second, proxyB)
	second.BindResponse("same-response")
	if first.RouteKey() == second.RouteKey() {
		t.Fatal("identical session strings leaked across accounts")
	}
	for _, tc := range []struct {
		account int64
		lease   *pluspool.Lease
	}{{1, first}, {2, second}} {
		recovered := acquire(t, r, tc.account, "pool", []string{proxyA, proxyB}, "", "same-response")
		if recovered.RouteKey() != tc.lease.RouteKey() || recovered.ProxyURL() != tc.lease.ProxyURL() {
			t.Fatal("response recovery crossed an account boundary")
		}
	}
}

func TestProxyLoadIsSharedAcrossPoolsAndAccounts(t *testing.T) {
	for _, tc := range []struct {
		name    string
		account int64
		pool    string
	}{{"other pool", 1, "other-pool"}, {"other account", 2, "pool"}, {"both", 2, "other-pool"}} {
		t.Run(tc.name, func(t *testing.T) {
			r := pluspool.New(pluspool.Options{})
			busy := acquire(t, r, 1, "pool", []string{proxyA}, "busy", "")
			requireProxy(t, acquire(t, r, tc.account, tc.pool, []string{proxyA, proxyB}, "new", ""), proxyB)
			busy.Release()
			// With no active requests, unexpired bound counts are global too.
			fresh := pluspool.New(pluspool.Options{})
			acquire(t, fresh, 1, "pool", []string{proxyA}, "idle", "").Release()
			requireProxy(t, acquire(t, fresh, tc.account, tc.pool, []string{proxyA, proxyB}, "new", ""), proxyB)
		})
	}
}

func TestProxyIdentityIncludesCredentialsAndEntireURL(t *testing.T) {
	for _, distinct := range []string{
		"http://user:different-secret@proxy-a.example:8080",
		"http://another-user:secret-a@proxy-a.example:8080",
		proxyA + "/another-path",
		proxyA + "?partition=other",
	} {
		r := pluspool.New(pluspool.Options{})
		acquire(t, r, 1, "pool", []string{proxyA}, "busy", "")
		requireProxy(t, acquire(t, r, 2, "other-pool", []string{proxyA, distinct}, "new", ""), distinct)
	}
}

func TestDuplicateProxyURLsDoNotWeightTieBreaking(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	for _, want := range []string{proxyA, proxyB, proxyA, proxyB} {
		if got := selected(t, r, proxyA, proxyA, proxyB); got != want {
			t.Fatalf("selected proxy %q, want %q", got, want)
		}
	}
}

func TestAmbiguousResponseAliasIsIgnored(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	second := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	first.BindResponse("colliding-response")
	second.BindResponse("colliding-response")
	first.BindResponse("colliding-response") // Rebinding cannot unpoison ambiguity.
	for session, want := range map[string]string{"first": first.RouteKey(), "second": second.RouteKey()} {
		if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "colliding-response").RouteKey() != want {
			t.Fatalf("ambiguous response overrode session %q", session)
		}
	}
	for _, session := range []string{"", "unseen"} {
		key := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "colliding-response").RouteKey()
		if key == first.RouteKey() || key == second.RouteKey() {
			t.Fatalf("ambiguous response chose an existing route for session %q", session)
		}
	}
}

func TestResponseIndexRetainsNewestMappingsAndNeverRejects(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	second := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	for _, id := range []string{"response-1", "response-2", "response-3"} {
		first.BindResponse(id)
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-1").RouteKey() == first.RouteKey() {
		t.Fatal("response index grew beyond its independent capacity")
	}
	for _, id := range []string{"response-2", "response-3"} {
		if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", id).RouteKey() != first.RouteKey() {
			t.Fatal("newest chain mappings were not retained")
		}
	}
	if acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "first", "response-1").RouteKey() != first.RouteKey() {
		t.Fatal("missing old response did not fall back to the stable session")
	}
	second.BindResponse("response-second")
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-second").RouteKey() != second.RouteKey() {
		t.Fatal("response capacity incorrectly prevented a new mapping")
	}
	// At capacity with every binding active, a new session is served without one.
	third := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "third", "")
	if third.RouteKey() == first.RouteKey() || third.RouteKey() == second.RouteKey() {
		t.Fatal("a new session reused an existing route")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "third", "").RouteKey() == third.RouteKey() {
		t.Fatal("a session was registered although every binding was active")
	}
	for session, want := range map[string]string{"first": first.RouteKey(), "second": second.RouteKey()} {
		if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "").RouteKey() != want {
			t.Fatal("serving an unbound request evicted an active route")
		}
	}
}

func TestStableSessionAliasesAreBounded(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	first.BindResponse("response")
	for _, session := range []string{"alias-1", "alias-2"} {
		if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "response").RouteKey() != first.RouteKey() {
			t.Fatal("stable-session alias changed the canonical key")
		}
	}
	// The alias index is full and every binding is active: alias-3 still
	// follows its previous response, but is not registered.
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "alias-3", "response").RouteKey() != first.RouteKey() {
		t.Fatal("a full alias index broke previous-response recovery")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "alias-3", "").RouteKey() == first.RouteKey() {
		t.Fatal("session alias index grew without a bound")
	}
	for _, session := range []string{"alias-1", "alias-2"} {
		if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "").RouteKey() != first.RouteKey() {
			t.Fatal("alias capacity evicted an active session")
		}
	}
	acquire(t, r, 1, "pool", []string{proxyB}, "", "")
	acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response")
}

func TestBlankAndOversizedResponseIDsDoNotReplaceValidMappings(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "stable", "")
	first.BindResponse("valid")
	for _, id := range []string{"", " \t\r\n", strings.Repeat("x", 1025)} {
		first.BindResponse(id)
	}
	if acquire(t, r, 1, "pool", []string{proxyA}, "", "valid").RouteKey() != first.RouteKey() {
		t.Fatal("invalid response IDs displaced a valid alias")
	}
	largestValid := strings.Repeat("y", 1024)
	first.BindResponse(largestValid)
	if acquire(t, r, 1, "pool", []string{proxyA}, "", largestValid).RouteKey() != first.RouteKey() {
		t.Fatal("reasonable-length response ID was not retained")
	}
	if acquire(t, r, 1, "pool", []string{proxyA}, "", strings.Repeat("x", 1025)).RouteKey() == first.RouteKey() {
		t.Fatal("oversized previous response recovered a route")
	}
}

func TestExpiredBindingsRemoveAllAliasesAndCannotBeResurrected(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Hour, MaxBindings: 1, Now: func() time.Time { return now }})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
	first.BindResponse("old-response")
	first.Release()
	now = now.Add(time.Hour + time.Nanosecond)
	first.BindResponse("late-response") // A stale lease may not resurrect its route.
	for _, previous := range []string{"old-response", "late-response"} {
		lease := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", previous)
		if lease.RouteKey() == first.RouteKey() {
			t.Fatal("expired response alias remained routable")
		}
		lease.Release()
	}
	next := acquire(t, r, 1, "pool", []string{proxyB}, "session", "")
	if next.RouteKey() == first.RouteKey() {
		t.Fatal("expired session retained its original route")
	}
	next.BindResponse("new-response")
	first.BindResponse("late-response")
	if acquire(t, r, 1, "pool", []string{proxyB}, "", "new-response").RouteKey() != next.RouteKey() {
		t.Fatal("expired route did not free response capacity for its replacement")
	}
}

func TestExpiredBindingsNoLongerAffectBoundSessionTieCounts(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Hour, Now: func() time.Time { return now }})
	acquire(t, r, 1, "pool", []string{proxyA}, "expired", "").Release()
	now = now.Add(30 * time.Minute)
	acquire(t, r, 1, "pool", []string{proxyB}, "unexpired", "").Release()
	now = now.Add(31 * time.Minute)
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "new", ""), proxyA)
}

func TestDefaultIdleTTLIs24HoursAndRepeatedReleaseDoesNotRefreshIt(t *testing.T) {
	for _, configuredTTL := range []time.Duration{0, -time.Second} {
		t.Run(configuredTTL.String(), func(t *testing.T) {
			now := time.Unix(1_000_000, 0)
			r := pluspool.New(pluspool.Options{IdleTTL: configuredTTL, Now: func() time.Time { return now }})
			first := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
			first.Release()
			now = now.Add(24 * time.Hour)
			same := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
			if same.RouteKey() != first.RouteKey() {
				t.Fatal("default TTL expired before more than 24 idle hours")
			}
			same.Release()
			now = now.Add(24*time.Hour + time.Nanosecond)
			first.Release()
			next := acquire(t, r, 1, "pool", []string{proxyB}, "session", "")
			if next.RouteKey() == first.RouteKey() {
				t.Fatal("repeated release refreshed the default idle TTL")
			}
		})
	}
}

func TestDefaultCapacityEvictsLeastRecentlyUsedIdleBinding(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{Now: func() time.Time { return now }})
	keys := make([]string, 2)
	for i := range 65536 {
		now = now.Add(time.Nanosecond)
		lease, err := r.Acquire(1, "pool", []string{proxyA}, fmt.Sprintf("session-%d", i), "")
		if err != nil || lease == nil {
			t.Fatalf("default capacity rejected slot %d: %v", i, err)
		}
		if i < len(keys) {
			keys[i] = lease.RouteKey()
		}
		lease.Release()
	}
	now = now.Add(time.Nanosecond)
	extra, err := r.Acquire(1, "pool", []string{proxyA}, "one-more", "")
	if err != nil || extra == nil {
		t.Fatalf("capacity rejected a new session: %v", err)
	}
	extra.Release()
	if acquire(t, r, 1, "pool", []string{proxyA}, "session-1", "").RouteKey() != keys[1] {
		t.Fatal("capacity evicted more than the least recently used binding")
	}
	if acquire(t, r, 1, "pool", []string{proxyA}, "session-0", "").RouteKey() == keys[0] {
		t.Fatal("the least recently used idle binding was not evicted")
	}
}

func TestRequestsWithoutSessionNeverTakeBindingSlots(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	for range 100 {
		lease, err := r.Acquire(1, "pool", []string{proxyA}, "", "")
		if err != nil {
			t.Fatal(err)
		}
		lease.Release()
	}
	stable := acquire(t, r, 1, "pool", []string{proxyA}, "stable", "")
	stable.Release()
	selected(t, r, proxyA)
	if acquire(t, r, 1, "pool", []string{proxyA}, "stable", "").RouteKey() != stable.RouteKey() {
		t.Fatal("requests without a session consumed the only binding slot")
	}
}

func TestLongSessionSecretsHaveBoundedOpaqueDistinctRouteKeys(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	secret := strings.Repeat("sensitive-session-secret-", 1<<15)
	first := acquire(t, r, 1, "pool", []string{proxyA}, secret, "")
	if key := first.RouteKey(); key == "" || len(key) > 128 || strings.Contains(key, "sensitive") {
		t.Fatal("route partition key retained raw session material or grew with its length")
	}
	second := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, secret+"different", "")
	requireProxy(t, second, proxyB)
	if second.RouteKey() == first.RouteKey() {
		t.Fatal("long sessions were truncated into the same identity")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, secret, "").RouteKey() != first.RouteKey() {
		t.Fatal("long session lost its stable route")
	}
}

func TestRemovedNodeOrChangedCredentialsMoveTheRoute(t *testing.T) {
	for _, tc := range []struct {
		name string
		pool string
		urls []string
		want string
	}{
		{"node removed", "pool", []string{proxyB}, proxyB},
		{"credentials changed", "pool", []string{proxyAChanged}, proxyAChanged},
		{"pool reassigned with the same node", "another-pool", []string{proxyB, proxyA}, proxyA},
	} {
		for _, recovery := range []string{"session", "previous response"} {
			t.Run(tc.name+" via "+recovery, func(t *testing.T) {
				r := pluspool.New(pluspool.Options{})
				first := acquire(t, r, 1, "pool", []string{proxyA}, "session-secret", "")
				first.BindResponse("response")
				session, previous := "session-secret", ""
				if recovery != "session" {
					session, previous = "", "response"
				}
				moved := acquire(t, r, 1, tc.pool, tc.urls, session, previous)
				requireProxy(t, moved, tc.want)
				if moved.RouteKey() != first.RouteKey() {
					t.Fatal("moving a route changed its partition key")
				}
				requireProxy(t, first, proxyA) // Active requests keep their node.
				first.Release()
				moved.Release()
				again := acquire(t, r, 1, "pool", []string{proxyA, tc.want}, "session-secret", "")
				requireProxy(t, again, tc.want)
			})
		}
	}
}

func TestAliasesDoNotInflateBoundSessionTieCounts(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	first.BindResponse("response")
	first.Release()
	for _, session := range []string{"first-alias-1", "first-alias-2", "first-alias-3"} {
		acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "response").Release()
	}
	for _, session := range []string{"second", "third"} {
		acquire(t, r, 1, "pool", []string{proxyB}, session, "").Release()
	}
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "new", ""), proxyA)
}

func TestAnonymousChainsRetainNewestResponses(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	key := first.RouteKey()
	first.BindResponse("response-0")
	first.Release()
	for i := 1; i <= 256; i++ {
		previous := fmt.Sprintf("response-%d", i-1)
		next := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "", previous)
		if next.RouteKey() != key {
			t.Fatal("anonymous chain changed its route partition key")
		}
		next.BindResponse(fmt.Sprintf("response-%d", i))
		next.Release()
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-0").RouteKey() == key {
		t.Fatal("old anonymous-chain responses were not bounded")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-256").RouteKey() != key {
		t.Fatal("latest anonymous-chain response was not retained")
	}
}

func TestResponseRebindingRefreshesNewestOrderWithoutGrowingTheIndex(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "stable", "")
	first.BindResponse("response-1")
	first.BindResponse("response-2")
	first.BindResponse("response-1")
	first.BindResponse("response-3")
	for _, id := range []string{"response-1", "response-3"} {
		if acquire(t, r, 1, "pool", []string{proxyA}, "", id).RouteKey() != first.RouteKey() {
			t.Fatal("newest rebinding was not retained")
		}
	}
	if acquire(t, r, 1, "pool", []string{proxyA}, "", "response-2").RouteKey() == first.RouteKey() {
		t.Fatal("oldest last-bound response was not evicted")
	}
}

func TestResponseBindingDoesNotExtendIdleTTL(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Hour, Now: func() time.Time { return now }})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "stable", "")
	first.Release()
	now = now.Add(30 * time.Minute)
	first.BindResponse("late-but-valid")
	now = now.Add(31 * time.Minute)
	if acquire(t, r, 1, "pool", []string{proxyA}, "", "late-but-valid").RouteKey() == first.RouteKey() {
		t.Fatal("BindResponse extended the released route's idle TTL")
	}
}

func TestPreviousResponseRecoveryKeepsOneCanonicalPartitionKey(t *testing.T) {
	for _, initialSession := range []string{"", "original-session"} {
		t.Run("initial session="+initialSession, func(t *testing.T) {
			r := pluspool.New(pluspool.Options{})
			first := acquire(t, r, 1, "pool", []string{proxyA}, initialSession, "")
			key := first.RouteKey()
			first.BindResponse("response-1")
			first.Release()
			other := acquire(t, r, 1, "pool", []string{proxyB}, "", "")
			if other.RouteKey() == key || other.RouteKey() == "" {
				t.Fatal("anonymous requests must have fresh, nonblank partition keys")
			}

			previousOnly := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "", "response-1")
			requireProxy(t, previousOnly, proxyA)
			previousOnly.BindResponse("response-2")
			previousOnly.Release()
			recovered := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "recovered-session", "response-2")
			requireProxy(t, recovered, proxyA)
			recovered.BindResponse("response-3")
			recovered.Release()
			stableOnly := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "recovered-session", "")
			latestAlias := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "", "response-3")
			for _, lease := range []*pluspool.Lease{previousOnly, recovered, stableOnly, latestAlias} {
				if lease.RouteKey() != key {
					t.Fatal("response or stable-session alias changed the canonical route partition key")
				}
			}
		})
	}
}

func TestUnknownPreviousStartsANewRoute(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	acquire(t, r, 1, "pool", []string{proxyA}, "", "unknown-secret").Release()
	// The request without a session took no slot, so this session binds.
	first := acquire(t, r, 1, "pool", []string{proxyB}, "unseen-session", "unknown-secret")
	requireProxy(t, first, proxyB)
	first.BindResponse("account-one-response")
	first.Release()
	next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "unseen-session", "another-unknown")
	requireProxy(t, next, proxyB)
	if next.RouteKey() != first.RouteKey() {
		t.Fatal("unknown previous replaced a known stable session")
	}
	if acquire(t, r, 2, "pool", []string{proxyA, proxyB}, "", "account-one-response").RouteKey() == first.RouteKey() {
		t.Fatal("response aliases leaked across account boundaries")
	}
}

func TestPreviousResponseWinsOverConflictingSession(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	first.BindResponse("response-first")
	second := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	second.BindResponse("response-second")
	moved := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "second", "response-first")
	requireProxy(t, moved, proxyA)
	if moved.RouteKey() != first.RouteKey() {
		t.Fatal("the previous response did not win over a conflicting session")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "second", "").RouteKey() != first.RouteKey() {
		t.Fatal("the session did not follow its latest response chain")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "second", "response-second").RouteKey() != second.RouteKey() {
		t.Fatal("the session could not return to its original chain")
	}
}

func TestInvalidPoolsReturnCredentialFreeErrors(t *testing.T) {
	for _, tc := range []struct {
		name string
		pool string
		urls []string
	}{
		{"missing pool", "", []string{proxyA}},
		{"blank pool", " \t", []string{proxyA}},
		{"no nodes", "pool", nil},
		{"empty node", "pool", []string{proxyA, ""}},
		{"blank node", "pool", []string{" "}},
		{"relative URL", "pool", []string{"proxy.example:8080"}},
		{"missing host", "pool", []string{"http://"}},
		{"invalid credentials", "pool", []string{"http://user:secret%zz@proxy-a.example:8080"}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := pluspool.New(pluspool.Options{})
			lease, err := r.Acquire(1, tc.pool, tc.urls, "session-secret", "")
			if lease != nil {
				lease.Release()
			}
			if !errors.Is(err, pluspool.ErrInvalidPool) || lease != nil {
				t.Fatalf("invalid pool must fail without a lease: lease=%v err=%v", lease != nil, err)
			}
			if strings.Contains(err.Error(), "secret") || strings.Contains(err.Error(), "proxy-a") {
				t.Fatal("validation error exposed routing credentials")
			}
			requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA}, "session-secret", ""), proxyA)
		})
	}
}

func TestFinalTieBreakRotatesDeterministically(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	for _, want := range []string{proxyA, proxyB, proxyC, proxyA, proxyB, proxyC} {
		if got := selected(t, r, proxyA, proxyB, proxyC); got != want {
			t.Fatalf("selected proxy %q, want %q", got, want)
		}
	}
}

func TestReleaseStopsCountingAndIsIdempotent(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	acquire(t, r, 1, "pool", []string{proxyB}, "busy-b", "")
	first.Release()
	first.Release()
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "new-a", ""), proxyA)
	acquire(t, r, 1, "pool", []string{proxyA}, "another-a", "")
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "new-b", ""), proxyB)
}

func TestCapacityNeverEvictsLiveBindings(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Hour, MaxBindings: 1, Now: func() time.Time { return now }})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	key := first.RouteKey()
	now = now.Add(2 * time.Hour)
	// Every binding is active: a new session is served but not registered.
	unbound := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	if unbound.RouteKey() == key {
		t.Fatal("capacity pressure handed out a live route")
	}
	if acquire(t, r, 1, "pool", []string{proxyB}, "second", "").RouteKey() == unbound.RouteKey() {
		t.Fatal("a session was registered while every binding was active")
	}
	same := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "first", "")
	if same.RouteKey() != key {
		t.Fatal("a long-running route expired or was evicted")
	}
	same.Release()
	first.Release()
	// An idle but unexpired binding is evicted, least recently used first.
	next := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	requireProxy(t, next, proxyB)
	if next.RouteKey() == key {
		t.Fatal("an evicted route was reused")
	}
	if acquire(t, r, 1, "pool", []string{proxyB}, "second", "").RouteKey() != next.RouteKey() {
		t.Fatal("the session did not take the evicted slot")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "first", "").RouteKey() == key {
		t.Fatal("an evicted session kept its route")
	}
}

func TestSessionSticksAcrossLoadAndEquivalentPoolSnapshots(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 7, "stable-pool", []string{proxyA}, "secret-session", "")
	key := first.RouteKey()
	if key == "" || key == "secret-session" {
		t.Fatal("route partition key must be nonblank and opaque")
	}
	first.Release()
	acquire(t, r, 8, "another-pool", []string{proxyA}, "busy", "")

	for _, urls := range [][]string{{proxyB, proxyA, proxyC}, {proxyA, proxyB}, {proxyA}} {
		next := acquire(t, r, 7, "stable-pool", urls, "secret-session", "")
		requireProxy(t, next, proxyA)
		if next.RouteKey() != key {
			t.Error("a new pool snapshot changed the stable route partition key")
		}
		next.Release()
	}
}

func TestEqualLoadPrefersFewerBoundSessions(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	for _, session := range []string{"idle-1", "idle-2", "idle-3"} {
		acquire(t, r, 1, "pool", []string{proxyA}, session, "").Release()
	}
	acquire(t, r, 1, "pool", []string{proxyB}, "idle-b", "").Release()

	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "new", ""), proxyB)
}

func TestLeastActiveTakesPriorityOverBoundSessions(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	for _, session := range []string{"idle-1", "idle-2", "idle-3"} {
		acquire(t, r, 1, "pool", []string{proxyA}, session, "").Release()
	}
	acquire(t, r, 1, "pool", []string{proxyB}, "busy", "")

	lease := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "new", "")
	requireProxy(t, lease, proxyA)
}

func TestFailoverMovesRequestAndSessionToUntriedNodes(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	lease := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	requireProxy(t, lease, proxyA)
	if !lease.CanFailover() || !lease.Failover() {
		t.Fatal("a two-node pool did not offer its second node")
	}
	requireProxy(t, lease, proxyB)
	if lease.CanFailover() || lease.Failover() {
		t.Fatal("failover reused a node already tried by this request")
	}
	requireProxy(t, lease, proxyB)
	lease.Release()
	next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	requireProxy(t, next, proxyB)
	if next.RouteKey() != lease.RouteKey() {
		t.Fatal("failover changed the session's route partition key")
	}
}

func TestCoolingNodesAreAvoidedUntilTheyRecover(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{FailureCooldown: 10 * time.Second, MaxFailureCooldown: 25 * time.Second, Now: func() time.Time { return now }})
	acquire(t, r, 1, "pool", []string{proxyB}, "busy-b", "")
	fail(t, r, proxyA)
	// A is idle but cooling, so the busier healthy node wins.
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "new-1", ""), proxyB)
	now = now.Add(10 * time.Second)
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "new-2", ""), proxyA)
	// Consecutive failures double the cooldown up to its maximum.
	for _, cooldown := range []time.Duration{20 * time.Second, 25 * time.Second, 25 * time.Second} {
		fail(t, r, proxyA)
		now = now.Add(cooldown - time.Nanosecond)
		if got := selected(t, r, proxyA, proxyB); got != proxyB {
			t.Fatalf("node recovered before its %v cooldown elapsed", cooldown)
		}
		now = now.Add(time.Nanosecond)
		if got := selected(t, r, proxyA, proxyB); got != proxyA {
			t.Fatalf("node did not recover after its %v cooldown", cooldown)
		}
	}
}

func TestExistingSessionLeavesCoolingNodeAfterRepeatedFailures(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{Now: func() time.Time { return now }})
	first := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	requireProxy(t, first, proxyA)
	first.Release()
	fail(t, r, proxyA)
	// One transient failure does not move bound sessions; new sessions avoid A.
	stayed := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	requireProxy(t, stayed, proxyA)
	stayed.Release()
	if got := selected(t, r, proxyA, proxyB); got != proxyB {
		t.Fatal("a new session chose a cooling node")
	}
	fail(t, r, proxyA)
	moved := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	requireProxy(t, moved, proxyB)
	if moved.RouteKey() != first.RouteKey() {
		t.Fatal("moving off a cooling node changed the partition key")
	}
	moved.Release()
	now = now.Add(time.Hour)
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", ""), proxyB)
}

func TestRouteWithoutSessionCountsLoadOnTheCurrentNode(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "")
	requireProxy(t, first, proxyA)
	first.BindResponse("chain")
	first.Release() // A is now unreferenced and forgotten.
	acquire(t, r, 1, "pool", []string{proxyB}, "busy", "")
	chain1 := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "chain")
	chain2 := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "chain")
	requireProxy(t, chain1, proxyA)
	// A carries two active requests, B one: a new session must see that load.
	if got := selected(t, r, proxyA, proxyB); got != proxyB {
		t.Fatal("load of a chain without a session was counted on a forgotten node")
	}
	if !chain1.Failover() {
		t.Fatal("failover found no second node")
	}
	chain1.Release()
	chain2.Release()
	// A failed and is cooling; that must be visible although A has no load.
	if got := selected(t, r, proxyA, proxyB); got != proxyB {
		t.Fatal("a failure of a chain without a session was recorded on a forgotten node")
	}
}

func TestRoutesWithoutSessionShareOneConnectionPartition(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	second := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	if first.PartitionKey() != pluspool.AnonymousPartition || second.PartitionKey() != pluspool.AnonymousPartition || first.RouteKey() == second.RouteKey() {
		t.Fatal("routes without a session must share one partition but keep distinct route keys")
	}
	stable := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
	if stable.PartitionKey() != stable.RouteKey() || stable.PartitionKey() == pluspool.AnonymousPartition {
		t.Fatal("a session route must have its own partition")
	}
	first.BindResponse("chain")
	attached := acquire(t, r, 1, "pool", []string{proxyA}, "late-session", "chain")
	if attached.PartitionKey() != pluspool.AnonymousPartition {
		t.Fatal("a route's partition changed when a session attached")
	}
}

func TestAllNodesCoolingStillSelectsEarliestRecovery(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{FailureCooldown: time.Minute, Now: func() time.Time { return now }})
	fail(t, r, proxyA)
	now = now.Add(10 * time.Second)
	fail(t, r, proxyB)
	session := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "session", "")
	requireProxy(t, session, proxyA)
	session.Release()
	// A route stays on its node while no healthy alternative exists.
	fail(t, r, proxyA)
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "session", ""), proxyA)
}

func TestNodeReachableClearsCooldown(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	lease := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "")
	if !lease.Failover() {
		t.Fatal("failover found no second node")
	}
	if got := selected(t, r, proxyA, proxyB); got != proxyB {
		t.Fatal("a cooling node was selected")
	}
	reached := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	reached.NodeReachable()
	reached.Release()
	if got := selected(t, r, proxyA, proxyB); got != proxyA {
		t.Fatal("NodeReachable did not clear the cooldown")
	}
}

func TestConcurrentRequestsKeepCountingTheirOwnNode(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	second := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session", "")
	if !first.Failover() {
		t.Fatal("failover found no second node")
	}
	requireProxy(t, first, proxyB)
	requireProxy(t, second, proxyA) // An in-flight request keeps its node.
	second.NodeReachable()
	second.Release()
	first.Release()
	// Both nodes are idle, and the moved session is bound only to B.
	requireProxy(t, acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "new", ""), proxyA)
}
