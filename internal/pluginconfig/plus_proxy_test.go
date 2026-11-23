package pluginconfig

import (
	"encoding/json"
	"fmt"
	"math"
	"reflect"
	"strings"
	"testing"
)

func TestParsePlusProxyPoolsRoundTrip(t *testing.T) {
	cfg, normalized, err := Parse([]byte(`{
		"plus_proxy_pools":[
			{"id":" west-1 ","name":" West exit ","proxy_urls":[" http://user:secret@west.example:8080 ","socks5h://west.example:1080"]},
			{"id":"spare","name":"","proxy_urls":["https://spare.example:8443"]}
		],
		"plus_proxy_accounts":[{"account_id":42,"pool_id":" west-1 "},{"account_id":7,"pool_id":"west-1"}]
	}`))
	if err != nil {
		t.Fatalf("valid Plus proxy config rejected: %v", err)
	}
	wantPools := []PlusProxyPool{
		{ID: "west-1", Name: "West exit", ProxyURLs: []string{"http://user:secret@west.example:8080", "socks5h://west.example"}},
		{ID: "spare", ProxyURLs: []string{"https://spare.example:8443"}},
	}
	wantAccounts := []PlusProxyAccount{{AccountID: 42, PoolID: "west-1"}, {AccountID: 7, PoolID: "west-1"}}
	if !reflect.DeepEqual(cfg.PlusProxyPools, wantPools) || !reflect.DeepEqual(cfg.PlusProxyAccounts, wantAccounts) {
		t.Fatalf("unexpected config: pools=%#v accounts=%#v", cfg.PlusProxyPools, cfg.PlusProxyAccounts)
	}
	reparsed, secondJSON, err := Parse(normalized)
	if err != nil || !reflect.DeepEqual(reparsed.PlusProxyPools, wantPools) || !reflect.DeepEqual(reparsed.PlusProxyAccounts, wantAccounts) {
		t.Fatalf("normalized Plus proxy config must roundtrip unchanged: %v", err)
	}
	var first, second map[string]json.RawMessage
	if err := json.Unmarshal(normalized, &first); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(secondJSON, &second); err != nil {
		t.Fatal(err)
	}
	for _, key := range []string{"plus_proxy_pools", "plus_proxy_accounts"} {
		if string(first[key]) != string(second[key]) {
			t.Errorf("%s changed on roundtrip", key)
		}
	}
}

func TestPlusProxyPoolLookupIsExplicitAndReturnsSnapshot(t *testing.T) {
	input := []byte(`{"plus_proxy_pools":[{"id":"west","name":"West","proxy_urls":["http://west.example:8080"]}],"plus_proxy_accounts":[{"account_id":42,"pool_id":"west"}]}`)
	cfg, normalized, err := Parse(input)
	if err != nil {
		t.Fatal(err)
	}
	pool, ok := cfg.PlusProxyPool(42)
	if !ok || pool.ID != "west" || pool.ProxyURLs[0] != "http://west.example:8080" {
		t.Fatalf("explicit assignment not found: %#v, %v", pool, ok)
	}
	pool.ID = "changed"
	pool.ProxyURLs[0] = "http://mutated.example:8080"
	clear(input)
	clear(normalized)
	fresh, ok := cfg.PlusProxyPool(42)
	if !ok || fresh.ID != "west" || fresh.ProxyURLs[0] != "http://west.example:8080" {
		t.Fatal("lookup or input mutation changed the parsed configuration")
	}
	for _, accountID := range []int64{-1, 0, 7} {
		if _, ok := cfg.PlusProxyPool(accountID); ok {
			t.Errorf("account %d must not inherit a default pool", accountID)
		}
	}
	if _, ok := Default().PlusProxyPool(42); ok {
		t.Fatal("default config must not assign any account")
	}
	cfg.PlusProxyAccounts[0].PoolID = "missing"
	if _, ok := cfg.PlusProxyPool(42); ok {
		t.Fatal("dangling assignment must not select an unrelated pool")
	}
}

func TestParsePlusProxyRejectsInvalidAssignmentsAndPools(t *testing.T) {
	validPool := `{"id":"west","proxy_urls":["http://west.example:8080"]}`
	for _, tc := range []struct {
		name, input, field string
	}{
		{"empty id", `{"plus_proxy_pools":[{"id":"","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"blank id", `{"plus_proxy_pools":[{"id":" ","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"path id", `{"plus_proxy_pools":[{"id":"west/exit","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"invalid first character", `{"plus_proxy_pools":[{"id":"-west","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"non ASCII id", `{"plus_proxy_pools":[{"id":"出口","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"long id", `{"plus_proxy_pools":[{"id":"` + strings.Repeat("a", 65) + `","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"long name", `{"plus_proxy_pools":[{"id":"west","name":"` + strings.Repeat("名", 129) + `","proxy_urls":["http://a"]}]}`, "plus_proxy_pools"},
		{"duplicate pools", `{"plus_proxy_pools":[` + validPool + `,{"id":" west ","proxy_urls":["http://b"]}]}`, "plus_proxy_pools"},
		{"missing nodes", `{"plus_proxy_pools":[{"id":"west"}]}`, "proxy_urls"},
		{"empty nodes", `{"plus_proxy_pools":[{"id":"west","proxy_urls":[]}]}`, "proxy_urls"},
		{"null nodes", `{"plus_proxy_pools":[{"id":"west","proxy_urls":null}]}`, "proxy_urls"},
		{"null pool", `{"plus_proxy_pools":[null]}`, "plus_proxy_pools"},
		{"zero account", `{"plus_proxy_pools":[` + validPool + `],"plus_proxy_accounts":[{"account_id":0,"pool_id":"west"}]}`, "plus_proxy_accounts"},
		{"negative account", `{"plus_proxy_pools":[` + validPool + `],"plus_proxy_accounts":[{"account_id":-1,"pool_id":"west"}]}`, "plus_proxy_accounts"},
		{"duplicate account", `{"plus_proxy_pools":[` + validPool + `],"plus_proxy_accounts":[{"account_id":42,"pool_id":"west"},{"account_id":42,"pool_id":"west"}]}`, "plus_proxy_accounts"},
		{"missing pool", `{"plus_proxy_accounts":[{"account_id":42,"pool_id":"west"}]}`, "pool_id"},
		{"blank assignment", `{"plus_proxy_pools":[` + validPool + `],"plus_proxy_accounts":[{"account_id":42,"pool_id":" "}]}`, "pool_id"},
		{"null assignment", `{"plus_proxy_accounts":[null]}`, "plus_proxy_accounts"},
		{"unknown pool field", `{"plus_proxy_pools":[{"id":"west","proxy_urls":["http://a"],"default":true}]}`, "unknown field"},
		{"assignment cannot set plan", `{"plus_proxy_pools":[` + validPool + `],"plus_proxy_accounts":[{"account_id":42,"pool_id":"west","plan":"plus"}]}`, "unknown field"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cfg, normalized, err := Parse([]byte(tc.input))
			if err == nil || !strings.Contains(err.Error(), tc.field) {
				t.Fatalf("want %s validation error, got %v", tc.field, err)
			}
			if !reflect.DeepEqual(cfg, Config{}) || normalized != nil {
				t.Fatal("invalid config must return zero config and no normalized JSON")
			}
		})
	}
}

func TestPlusProxyConfigurationLimits(t *testing.T) {
	makeConfig := func(poolCount, nodesPerPool, accountCount int) Config {
		cfg := Default()
		for i := 0; i < poolCount; i++ {
			pool := PlusProxyPool{ID: fmt.Sprintf("pool-%d", i)}
			for j := 0; j < nodesPerPool; j++ {
				pool.ProxyURLs = append(pool.ProxyURLs, fmt.Sprintf("http://proxy-%d-%d.example:8080", i, j))
			}
			cfg.PlusProxyPools = append(cfg.PlusProxyPools, pool)
		}
		for i := 0; i < accountCount; i++ {
			cfg.PlusProxyAccounts = append(cfg.PlusProxyAccounts, PlusProxyAccount{AccountID: int64(i + 1), PoolID: "pool-0"})
		}
		return cfg
	}
	for _, tc := range []struct {
		name string
		cfg  Config
		want string
	}{
		{"32 pools", makeConfig(32, 1, 0), ""},
		{"33 pools", makeConfig(33, 1, 0), "32"},
		{"128 nodes", makeConfig(1, 128, 0), ""},
		{"129 nodes", makeConfig(1, 129, 0), "128"},
		{"1024 total nodes", makeConfig(8, 128, 0), ""},
		{"1152 total nodes", makeConfig(9, 128, 0), "1024"},
		{"1024 accounts", makeConfig(1, 1, 1024), ""},
		{"1025 accounts", makeConfig(1, 1, 1025), "1024"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			input, err := json.Marshal(tc.cfg)
			if err != nil {
				t.Fatal(err)
			}
			_, _, parseErr := Parse(input)
			for _, err := range []error{tc.cfg.Validate(), parseErr} {
				if tc.want == "" && err != nil {
					t.Fatalf("boundary config rejected: %v", err)
				}
				if tc.want != "" && (err == nil || !strings.Contains(err.Error(), tc.want)) {
					t.Fatalf("want limit error containing %q, got %v", tc.want, err)
				}
			}
		})
	}
	cfg := makeConfig(1, 1, 1)
	cfg.PlusProxyPools[0].ID = "A" + strings.Repeat("a._-", 15) + strings.Repeat("z", 3)
	cfg.PlusProxyPools[0].Name = strings.Repeat("名", 128)
	cfg.PlusProxyAccounts[0] = PlusProxyAccount{AccountID: math.MaxInt64, PoolID: cfg.PlusProxyPools[0].ID}
	input, err := json.Marshal(cfg)
	if err != nil {
		t.Fatal(err)
	}
	parsed, _, err := Parse(input)
	if err != nil {
		t.Fatalf("valid bounded identifiers and int64 account IDs must work: %v", err)
	}
	if _, ok := parsed.PlusProxyPool(math.MaxInt64); !ok {
		t.Fatal("large int64 account assignment lost")
	}
}

func TestParsePlusProxyCanonicalURLsAndDeduplication(t *testing.T) {
	cfg := Default()
	cfg.PlusProxyPools = []PlusProxyPool{{ID: "west", ProxyURLs: []string{
		" HTTP://User:p%40ss@PROXY.Example:080/ ",
		"http://User:p%40ss@proxy.example",
		"http://User:other@proxy.example:80/",
		"HTTPS://Proxy.Example:443/",
		"SOCKS5://Proxy.Example:1080/",
		"socks5h://proxy.example:01080",
		"http://[2001:0DB8:0:0::1]:80/",
		"http://%75ser:%73ecret@HOST:8080/",
		"http://BÜCHER.example:8080/",
		"http://xn--bcher-kva.example:8080",
	}}}
	input, err := json.Marshal(cfg)
	if err != nil {
		t.Fatal(err)
	}
	parsed, normalized, err := Parse(input)
	if err != nil {
		t.Fatal(err)
	}
	want := []string{
		"http://User:p%40ss@proxy.example",
		"http://User:other@proxy.example",
		"https://proxy.example",
		"socks5://proxy.example",
		"socks5h://proxy.example",
		"http://[2001:db8::1]",
		"http://user:secret@host:8080",
		"http://xn--bcher-kva.example:8080",
	}
	if !reflect.DeepEqual(parsed.PlusProxyPools[0].ProxyURLs, want) {
		t.Fatalf("canonical full URLs must be deduplicated without discarding credentials: %#v", parsed.PlusProxyPools[0].ProxyURLs)
	}
	again, _, err := Parse(normalized)
	if err != nil || !reflect.DeepEqual(again.PlusProxyPools, parsed.PlusProxyPools) {
		t.Fatalf("canonical URLs must be stable after saving: %v", err)
	}
}

func TestPlusProxyURLsRejectJunkWithoutLeakingCredentials(t *testing.T) {
	for index, raw := range []string{
		"", " ", "proxy.example:8080", "ftp://private-user:private-password@proxy.example:21",
		"http:///", "http://private-user:private-password@", "http:proxy.example",
		"http://private-user:private-password@proxy.example/path", "http://proxy.example/.",
		"http://proxy.example/%2f", "http://proxy.example?junk=1", "http://proxy.example?",
		"http://proxy.example#fragment", "http://proxy.example#", "http://proxy.example/#",
		"http://proxy.example:0", "http://proxy.example:65536", "http://proxy.example:abc", "http://proxy.example:",
		"http://2001:db8::1", "http://[not-an-ip]", "http://[2001:db8::1", "http://proxy.example\\evil",
		"http://private-user:bad%password@proxy.example", "http://private-user:private-password@proxy.\nexample",
		"http://private-user:" + strings.Repeat("x", 4096) + "@proxy.example",
	} {
		t.Run(fmt.Sprintf("url-%d", index), func(t *testing.T) {
			cfg := Default()
			cfg.PlusProxyPools = []PlusProxyPool{{ID: "west", ProxyURLs: []string{raw}}}
			input, err := json.Marshal(cfg)
			if err != nil {
				t.Fatal(err)
			}
			_, _, parseErr := Parse(input)
			for _, err := range []error{cfg.Validate(), parseErr} {
				if err == nil || !strings.Contains(err.Error(), "proxy_urls") {
					t.Fatalf("expected invalid proxy URL error, got %v", err)
				}
				if strings.Contains(err.Error(), "private-user") || strings.Contains(err.Error(), "private-password") || strings.Contains(err.Error(), "bad%password") {
					t.Fatalf("URL credentials leaked in error: %v", err)
				}
			}
		})
	}
}

func TestPlusProxyValidationDoesNotMutateConfiguration(t *testing.T) {
	cfg := Default()
	cfg.PlusProxyPools = []PlusProxyPool{{ID: "west", Name: " Display ", ProxyURLs: []string{" HTTP://HOST:80/ ", "http://host"}}}
	cfg.PlusProxyAccounts = []PlusProxyAccount{{AccountID: 42, PoolID: "west"}}
	before, err := json.Marshal(cfg)
	if err != nil {
		t.Fatal(err)
	}
	if err := cfg.Validate(); err != nil {
		t.Fatal(err)
	}
	after, err := json.Marshal(cfg)
	if err != nil || string(after) != string(before) {
		t.Fatal("Validate must not normalize or deduplicate caller-owned nested slices")
	}
	first, normalized, err := Parse(before)
	if err != nil {
		t.Fatal(err)
	}
	second, _, err := Parse(before)
	if err != nil {
		t.Fatal(err)
	}
	first.PlusProxyPools[0].ID = "changed"
	first.PlusProxyPools[0].ProxyURLs[0] = "http://changed"
	first.PlusProxyAccounts[0].PoolID = "changed"
	fromNormalized, _, err := Parse(normalized)
	if err != nil {
		t.Fatal(err)
	}
	for _, candidate := range []Config{second, fromNormalized} {
		pool, ok := candidate.PlusProxyPool(42)
		if !ok || pool.ID != "west" || pool.Name != "Display" || !reflect.DeepEqual(pool.ProxyURLs, []string{"http://host"}) {
			t.Fatal("a parsed config mutation must not change another Parse result or normalized JSON")
		}
	}
}

func TestParsePlusProxyDefaultsPreserveGlobalProxy(t *testing.T) {
	for _, tc := range []struct {
		name, input, wantProxy string
	}{
		{"empty", "", "http://account.example:8080"},
		{"explicit null pools", `{"plus_proxy_pools":null,"plus_proxy_accounts":null}`, "http://account.example:8080"},
		{"explicit empty pools", `{"plus_proxy_pools":[],"plus_proxy_accounts":[]}`, "http://account.example:8080"},
		{"legacy account", `{"proxy_mode":"account"}`, "http://account.example:8080"},
		{"legacy disabled", `{"proxy_mode":"disabled"}`, "direct"},
		{"legacy fixed", `{"proxy_mode":"fixed","fixed_proxy_url":"socks5://fixed.example:1080"}`, "socks5://fixed.example:1080"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cfg, normalized, err := Parse([]byte(tc.input))
			if err != nil {
				t.Fatal(err)
			}
			var fields map[string]json.RawMessage
			if err := json.Unmarshal(normalized, &fields); err != nil {
				t.Fatal(err)
			}
			for _, key := range []string{"plus_proxy_pools", "plus_proxy_accounts"} {
				if string(fields[key]) != "[]" {
					t.Errorf("%s must default to an empty array, got %s", key, fields[key])
				}
			}
			_, got, err := cfg.ResolveProxy("http://account.example:8080")
			if err != nil || got != tc.wantProxy {
				t.Fatalf("legacy proxy changed: got %q, %v; want %q", got, err, tc.wantProxy)
			}
		})
	}
}
