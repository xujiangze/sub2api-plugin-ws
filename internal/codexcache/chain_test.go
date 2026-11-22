package codexcache_test

import (
	"encoding/json"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
)

func chainBody(t *testing.T, previous string) []byte {
	t.Helper()
	fields := map[string]any{
		"model": "gpt-6.2-sol", "instructions": defaultInstructions(t, "gpt-6.2-sol"),
		"input": []any{map[string]any{"role": "user", "content": "next"}},
	}
	if previous != "" {
		fields["previous_response_id"] = previous
	}
	return requestBody(t, fields)
}

func TestChainRequiresCompletionAndPreservesDelta(t *testing.T) {
	cache := codexcache.New(codexcache.Options{})
	identity := codexcache.Identity{AccountID: 12, Upstream: [32]byte{1}}
	_, first := cache.Prepare(chainBody(t, ""), identity)
	delta := chainBody(t, "resp_first")
	if got, pending := cache.Prepare(delta, identity); string(got) != string(delta) || pending != nil {
		t.Fatal("uncompleted response chain was trusted")
	}
	cache.Complete(first, "resp_first")
	rewritten, second := cache.Prepare(delta, identity)
	if second == nil {
		t.Fatal("completed response chain was not inherited")
	}
	var got struct {
		Instructions string            `json:"instructions"`
		Previous     string            `json:"previous_response_id"`
		Input        []json.RawMessage `json:"input"`
	}
	_ = json.Unmarshal(rewritten, &got)
	if got.Instructions != "" || got.Previous != "resp_first" || len(got.Input) != 1 || string(got.Input[0]) != `{"content":"next","role":"user"}` {
		t.Fatalf("delta was replaced or duplicated: %s", rewritten)
	}
	cache.Complete(second, "resp_second")
	if _, third := cache.Prepare(chainBody(t, "resp_second"), identity); third == nil {
		t.Fatal("response chain did not extend")
	}
}

func TestChainIdentityExpiryCapacityAndClear(t *testing.T) {
	now := time.Unix(1700000000, 0)
	cache := codexcache.New(codexcache.Options{Capacity: 2, TTL: time.Minute, Now: func() time.Time { return now }})
	identity := codexcache.Identity{AccountID: 12, Upstream: [32]byte{1}}
	_, first := cache.Prepare(chainBody(t, ""), identity)
	cache.Complete(first, "r1")
	for _, other := range []codexcache.Identity{
		{AccountID: 13, Upstream: [32]byte{1}},
		{AccountID: 12, Upstream: [32]byte{2}},
		{AccountID: 12, Upstream: [32]byte{1}, Scope: [32]byte{1}},
	} {
		body := chainBody(t, "r1")
		if got, pending := cache.Prepare(body, other); string(got) != string(body) || pending != nil {
			t.Fatal("response chain leaked across identities")
		}
	}
	cache.Complete(first, "r2")
	cache.Complete(first, "r3")
	if _, pending := cache.Prepare(chainBody(t, "r1"), identity); pending != nil {
		t.Fatal("oldest entry was not bounded by capacity")
	}
	if _, pending := cache.Prepare(chainBody(t, "r3"), identity); pending == nil {
		t.Fatal("newest entry was evicted")
	}
	now = now.Add(time.Minute)
	if _, pending := cache.Prepare(chainBody(t, "r3"), identity); pending != nil {
		t.Fatal("expired chain was trusted")
	}
	cache.Complete(first, "r4")
	cache.Clear()
	cache.Complete(first, "in_flight_old_generation")
	for _, id := range []string{"r4", "in_flight_old_generation"} {
		if _, pending := cache.Prepare(chainBody(t, id), identity); pending != nil {
			t.Fatal("clear did not invalidate old or in-flight chain")
		}
	}
}

func TestChainConcurrentRequests(t *testing.T) {
	cache := codexcache.New(codexcache.Options{Capacity: 100})
	identity := codexcache.Identity{AccountID: 12}
	_, first := cache.Prepare(chainBody(t, ""), identity)
	body := chainBody(t, "root")
	cache.Complete(first, "root")
	var wg sync.WaitGroup
	for i := range 32 {
		wg.Go(func() {
			_, pending := cache.Prepare(body, identity)
			if pending == nil {
				t.Error("completed common parent was lost")
				return
			}
			cache.Complete(pending, fmt.Sprintf("child_%d", i))
		})
	}
	wg.Wait()
}
