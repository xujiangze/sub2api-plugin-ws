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
	proxyA = "http://user:secret-a@proxy-a.example:8080"
	proxyB = "http://user:secret-b@proxy-b.example:8080"
	proxyC = "socks5://user:secret-c@proxy-c.example:1080"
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
			key = lease.SessionKey()
		}
		requireProxy(t, lease, proxyA)
		if lease.SessionKey() != key {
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
	if same.SessionKey() != key {
		t.Fatal("concurrent releases replaced the sticky binding")
	}
}

func TestConcurrentBindingReleaseAndReadsAreSafe(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "session", "")
	key := first.SessionKey()
	const workers = 96
	var group sync.WaitGroup
	for i := range workers {
		group.Go(func() {
			first.BindResponse(fmt.Sprintf("response-%d", i))
			first.Release()
			if first.SessionKey() != key || first.ProxyURL() != proxyA {
				t.Error("lease route changed during concurrent operations")
			}
		})
	}
	group.Wait()
	for i := range workers {
		alias := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", fmt.Sprintf("response-%d", i))
		if alias.SessionKey() != key {
			t.Fatal("concurrently bound response changed the route partition")
		}
		alias.Release()
	}
	acquire(t, r, 2, "other-pool", []string{proxyB}, "busy", "")
	requireProxy(t, acquire(t, r, 2, "other-pool", []string{proxyB, proxyA}, "new", ""), proxyA)
}

func TestSessionsAndResponsesAreAccountScoped(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "same-session", "")
	first.BindResponse("same-response")
	second := acquire(t, r, 2, "pool", []string{proxyA, proxyB}, "same-session", "")
	requireProxy(t, second, proxyB)
	second.BindResponse("same-response")
	if first.SessionKey() == second.SessionKey() {
		t.Fatal("identical session strings leaked across accounts")
	}
	for _, tc := range []struct {
		account int64
		lease   *pluspool.Lease
	}{{1, first}, {2, second}} {
		recovered := acquire(t, r, tc.account, "pool", []string{proxyA, proxyB}, "", "same-response")
		if recovered.SessionKey() != tc.lease.SessionKey() || recovered.ProxyURL() != tc.lease.ProxyURL() {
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
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Nanosecond, Now: func() time.Time { return now }})
	for _, want := range []string{proxyA, proxyB, proxyA, proxyB} {
		lease := acquire(t, r, 1, "pool", []string{proxyA, proxyA, proxyB}, "", "")
		requireProxy(t, lease, want)
		lease.Release()
		now = now.Add(2 * time.Nanosecond)
	}
}

func TestResponseCollisionFailsClosedForAnonymousContinuations(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	second := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	first.BindResponse("colliding-response")
	second.BindResponse("colliding-response")
	first.BindResponse("colliding-response") // Rebinding cannot unpoison ambiguity.
	for _, session := range []string{"", "first", "second", "unseen"} {
		lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB}, session, "colliding-response")
		if lease != nil {
			lease.Release()
		}
		if !errors.Is(err, pluspool.ErrBindingConflict) || lease != nil {
			t.Fatalf("ambiguous response chose a route: session=%q lease=%v err=%v", session, lease != nil, err)
		}
	}
	for _, original := range []*pluspool.Lease{first, second} {
		session := "first"
		if original == second {
			session = "second"
		}
		next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "")
		if next.SessionKey() != original.SessionKey() {
			t.Fatal("response collision damaged an unambiguous stable session")
		}
	}
}

func TestResponseIndexRetainsNewestMappingsWithoutEvictingRoutes(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	second := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	for _, id := range []string{"response-1", "response-2", "response-3"} {
		first.BindResponse(id)
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB}, "", "response-1")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
		t.Fatal("response index grew beyond its independent capacity")
	}
	for _, id := range []string{"response-2", "response-3"} {
		next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", id)
		if next.SessionKey() != first.SessionKey() {
			t.Fatal("newest chain mappings were not retained")
		}
	}
	fallback := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "first", "response-1")
	if fallback.SessionKey() != first.SessionKey() {
		t.Fatal("missing old response did not fall back to the stable session")
	}
	second.BindResponse("response-second")
	recovered := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-second")
	if recovered.SessionKey() != second.SessionKey() {
		t.Fatal("response capacity incorrectly prevented a new mapping")
	}
	lease, err = r.Acquire(1, "pool", []string{proxyA, proxyB}, "third", "")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrCapacity) || lease != nil {
		t.Fatal("response eviction must not evict unexpired canonical routes")
	}
	for _, session := range []string{"first", "second"} {
		acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "")
	}
}

func TestStableSessionAliasesAreBoundedWithoutEvictingExistingOnes(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 2})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	first.BindResponse("response")
	for _, session := range []string{"alias-1", "alias-2"} {
		next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "response")
		if next.SessionKey() != first.SessionKey() {
			t.Fatal("stable-session alias changed the canonical key")
		}
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB}, "alias-3", "response")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrCapacity) || lease != nil {
		t.Fatal("session alias index must not grow without a bound")
	}
	for _, session := range []string{"alias-1", "alias-2"} {
		next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, session, "")
		if next.SessionKey() != first.SessionKey() {
			t.Fatal("alias capacity evicted an unexpired session")
		}
	}
	// Session aliases and canonical routes have independent capacity limits.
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
	if acquire(t, r, 1, "pool", []string{proxyA}, "", "valid").SessionKey() != first.SessionKey() {
		t.Fatal("invalid response IDs displaced a valid alias")
	}
	largestValid := strings.Repeat("y", 1024)
	first.BindResponse(largestValid)
	if acquire(t, r, 1, "pool", []string{proxyA}, "", largestValid).SessionKey() != first.SessionKey() {
		t.Fatal("reasonable-length response ID was not retained")
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA}, "", strings.Repeat("x", 1025))
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
		t.Fatal("oversized previous response invented a route")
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
		lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB}, "", previous)
		if lease != nil {
			lease.Release()
		}
		if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
			t.Fatal("expired response alias remained routable")
		}
	}
	next := acquire(t, r, 1, "pool", []string{proxyB}, "session", "")
	if next.SessionKey() == first.SessionKey() {
		t.Fatal("expired session retained its original route")
	}
	next.BindResponse("new-response")
	first.BindResponse("late-response")
	if acquire(t, r, 1, "pool", []string{proxyB}, "", "new-response").SessionKey() != next.SessionKey() {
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
			if same.SessionKey() != first.SessionKey() {
				t.Fatal("default TTL expired before more than 24 idle hours")
			}
			same.Release()
			now = now.Add(24*time.Hour + time.Nanosecond)
			first.Release()
			next := acquire(t, r, 1, "pool", []string{proxyB}, "session", "")
			if next.SessionKey() == first.SessionKey() {
				t.Fatal("repeated release refreshed the default idle TTL")
			}
		})
	}
}

func TestDefaultBindingCapacityIs65536(t *testing.T) {
	r := pluspool.New(pluspool.Options{Now: func() time.Time { return time.Unix(1_000_000, 0) }})
	var firstKey string
	for i := range 65536 {
		lease, err := r.Acquire(1, "pool", []string{proxyA}, fmt.Sprintf("session-%d", i), "")
		if err != nil || lease == nil {
			t.Fatalf("default capacity rejected slot %d: %v", i, err)
		}
		if i == 0 {
			firstKey = lease.SessionKey()
		}
		lease.Release()
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA}, "one-too-many", "")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrCapacity) || lease != nil {
		t.Fatal("default capacity did not stop at 65536 unexpired bindings")
	}
	if acquire(t, r, 1, "pool", []string{proxyA}, "session-0", "").SessionKey() != firstKey {
		t.Fatal("default capacity evicted an unexpired binding")
	}
}

func TestLongSessionSecretsHaveBoundedOpaqueDistinctRouteKeys(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	secret := strings.Repeat("sensitive-session-secret-", 1<<15)
	first := acquire(t, r, 1, "pool", []string{proxyA}, secret, "")
	if key := first.SessionKey(); key == "" || len(key) > 128 || strings.Contains(key, "sensitive") {
		t.Fatal("route partition key retained raw session material or grew with its length")
	}
	second := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, secret+"different", "")
	requireProxy(t, second, proxyB)
	if second.SessionKey() == first.SessionKey() {
		t.Fatal("long sessions were truncated into the same identity")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, secret, "").SessionKey() != first.SessionKey() {
		t.Fatal("long session lost its stable route")
	}
}

func TestPreviousRecoveryFailsClosedWhenNodeOrPoolChanges(t *testing.T) {
	for _, tc := range []struct {
		pool string
		urls []string
	}{
		{"pool", []string{proxyB}},
		{"pool", []string{"http://user:changed-secret@proxy-a.example:8080"}},
		{"changed-pool", []string{proxyA, proxyB}},
	} {
		r := pluspool.New(pluspool.Options{})
		first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
		first.BindResponse("response")
		for _, session := range []string{"", "new-stable-session"} {
			lease, err := r.Acquire(1, tc.pool, tc.urls, session, "response")
			if lease != nil {
				lease.Release()
			}
			if !errors.Is(err, pluspool.ErrBindingUnavailable) || lease != nil {
				t.Fatal("previous-response recovery migrated a removed or reassigned node")
			}
		}
		restored := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response")
		if restored.SessionKey() != first.SessionKey() {
			t.Fatal("unavailable previous route lost its original binding")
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

func TestAnonymousChainsRetainNewestResponsesAtRouteCapacity(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "", "")
	key := first.SessionKey()
	first.BindResponse("response-0")
	first.Release()
	for i := 1; i <= 256; i++ {
		previous := fmt.Sprintf("response-%d", i-1)
		next := acquire(t, r, 1, "pool", []string{proxyB, proxyA}, "", previous)
		if next.SessionKey() != key {
			t.Fatal("anonymous chain changed its route partition key")
		}
		next.BindResponse(fmt.Sprintf("response-%d", i))
		next.Release()
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA, proxyB}, "", "response-0")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
		t.Fatal("old anonymous-chain responses were not bounded")
	}
	if acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "", "response-256").SessionKey() != key {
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
		if acquire(t, r, 1, "pool", []string{proxyA}, "", id).SessionKey() != first.SessionKey() {
			t.Fatal("newest rebinding was not retained")
		}
	}
	lease, err := r.Acquire(1, "pool", []string{proxyA}, "", "response-2")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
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
	lease, err := r.Acquire(1, "pool", []string{proxyA}, "", "late-but-valid")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
		t.Fatal("BindResponse extended the released route's idle TTL")
	}
}

func TestPreviousResponseRecoveryKeepsOneCanonicalPartitionKey(t *testing.T) {
	for _, initialSession := range []string{"", "original-session"} {
		t.Run("initial session="+initialSession, func(t *testing.T) {
			r := pluspool.New(pluspool.Options{})
			first := acquire(t, r, 1, "pool", []string{proxyA}, initialSession, "")
			key := first.SessionKey()
			first.BindResponse("response-1")
			first.Release()
			other := acquire(t, r, 1, "pool", []string{proxyB}, "", "")
			if other.SessionKey() == key || other.SessionKey() == "" {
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
				if lease.SessionKey() != key {
					t.Fatal("response or stable-session alias changed the canonical route partition key")
				}
			}
		})
	}
}

func TestUnknownPreviousRequiresKnownStableSessionOrFallback(t *testing.T) {
	r := pluspool.New(pluspool.Options{MaxBindings: 1})
	for _, session := range []string{"", "unseen-session"} {
		lease, err := r.Acquire(1, "pool", []string{proxyA}, session, "unknown-secret")
		if lease != nil {
			lease.Release()
		}
		if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
			t.Fatalf("unknown previous without a known binding must preserve caller fallback: lease=%v err=%v", lease != nil, err)
		}
	}
	// Neither failed acquisition may create a binding or consume capacity.
	first := acquire(t, r, 1, "pool", []string{proxyB}, "unseen-session", "")
	requireProxy(t, first, proxyB)
	first.BindResponse("account-one-response")
	first.Release()
	next := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "unseen-session", "another-unknown")
	requireProxy(t, next, proxyB)
	if next.SessionKey() != first.SessionKey() {
		t.Fatal("unknown previous replaced a known stable session")
	}
	lease, err := r.Acquire(2, "pool", []string{proxyA, proxyB}, "", "account-one-response")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrUnknownPrevious) || lease != nil {
		t.Fatal("response aliases must not leak across account boundaries")
	}
}

func TestConflictingExistingBindingsFailClosedEvenOnSameProxy(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	first.BindResponse("response-first")
	second := acquire(t, r, 1, "pool", []string{proxyA}, "second", "")
	second.BindResponse("response-second")
	lease, err := r.Acquire(1, "pool", []string{proxyA}, "second", "response-first")
	if lease != nil {
		lease.Release()
	}
	if !errors.Is(err, pluspool.ErrBindingConflict) || lease != nil {
		t.Fatalf("conflicting session/previous must fail closed: lease=%v err=%v", lease != nil, err)
	}
	restored := acquire(t, r, 1, "pool", []string{proxyA}, "second", "response-second")
	if restored.SessionKey() != second.SessionKey() || restored.SessionKey() == first.SessionKey() {
		t.Fatal("conflict mutated an existing binding")
	}
}

func TestBoundNodeRemovalOrPoolReassignmentFailsClosed(t *testing.T) {
	for _, tc := range []struct {
		name string
		pool string
		urls []string
	}{
		{"node removed", "pool", []string{proxyB}},
		{"credentials changed", "pool", []string{"http://user:new-secret@proxy-a.example:8080"}},
		{"pool reassigned", "another-pool", []string{proxyA, proxyB}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := pluspool.New(pluspool.Options{})
			first := acquire(t, r, 1, "pool", []string{proxyA}, "session-secret", "")
			for attempt := 0; attempt < 2; attempt++ {
				lease, err := r.Acquire(1, tc.pool, tc.urls, "session-secret", "")
				if lease != nil {
					lease.Release()
				}
				if !errors.Is(err, pluspool.ErrBindingUnavailable) || lease != nil {
					t.Fatalf("changed configuration migrated a binding: lease=%v err=%v", lease != nil, err)
				}
				if strings.Contains(err.Error(), "secret") || strings.Contains(err.Error(), "proxy-a") {
					t.Fatal("configuration error exposed routing credentials")
				}
				requireProxy(t, first, proxyA) // Existing active requests are unaffected.
				first.Release()                // It must also fail after release, before TTL.
			}
			restored := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "session-secret", "")
			if restored.SessionKey() != first.SessionKey() {
				t.Fatal("failed acquisition damaged the original binding")
			}
		})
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
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Nanosecond, MaxBindings: 1, Now: func() time.Time { return now }})
	for _, want := range []string{proxyA, proxyB, proxyC, proxyA, proxyB, proxyC} {
		lease := acquire(t, r, 1, "pool", []string{proxyA, proxyB, proxyC}, "", "")
		requireProxy(t, lease, want)
		lease.Release()
		now = now.Add(2 * time.Nanosecond) // All counts are tied at zero on each turn.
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

func TestExpiryAndCapacityNeverEvictLiveOrUnexpiredBindings(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	r := pluspool.New(pluspool.Options{IdleTTL: time.Hour, MaxBindings: 1, Now: func() time.Time { return now }})
	first := acquire(t, r, 1, "pool", []string{proxyA}, "first", "")
	key := first.SessionKey()
	assertCapacity := func() {
		t.Helper()
		lease, err := r.Acquire(1, "pool", []string{proxyB}, "second", "")
		if lease != nil {
			lease.Release()
		}
		if !errors.Is(err, pluspool.ErrCapacity) || lease != nil {
			t.Fatalf("capacity must fail without a lease, got lease=%v err=%v", lease != nil, err)
		}
	}

	now = now.Add(2 * time.Hour)
	assertCapacity() // Even a long-running lease must never expire.
	same := acquire(t, r, 1, "pool", []string{proxyA, proxyB}, "first", "")
	if same.SessionKey() != key {
		t.Fatal("capacity pressure replaced a live session")
	}
	same.Release()
	first.Release() // Idle TTL starts at release, not at acquisition.
	now = now.Add(time.Hour)
	assertCapacity() // Expiry is strictly greater than TTL, not greater-or-equal.
	now = now.Add(time.Nanosecond)
	next := acquire(t, r, 1, "pool", []string{proxyB}, "second", "")
	requireProxy(t, next, proxyB)
	if next.SessionKey() == key {
		t.Fatal("expired binding was reused")
	}
}

func TestSessionSticksAcrossLoadAndEquivalentPoolSnapshots(t *testing.T) {
	r := pluspool.New(pluspool.Options{})
	first := acquire(t, r, 7, "stable-pool", []string{proxyA}, "secret-session", "")
	key := first.SessionKey()
	if key == "" || key == "secret-session" {
		t.Fatal("route partition key must be nonblank and opaque")
	}
	first.Release()
	acquire(t, r, 8, "another-pool", []string{proxyA}, "busy", "")

	for _, urls := range [][]string{{proxyB, proxyA, proxyC}, {proxyA, proxyB}, {proxyA}} {
		next := acquire(t, r, 7, "stable-pool", urls, "secret-session", "")
		requireProxy(t, next, proxyA)
		if next.SessionKey() != key {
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
