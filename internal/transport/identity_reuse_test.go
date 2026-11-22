package transport

import (
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

func TestAcquireIdentityDescribesReusedClientNotNewCredentialInput(t *testing.T) {
	cfg := pluginconfig.Default()
	cfg.ProxyMode = "account"
	pool := New(cfg)
	clientA, releaseA, _, identityA, err := pool.AcquireWithIdentity(12, 1, "http://alice:one@127.0.0.1:31337")
	if err != nil {
		t.Fatal(err)
	}
	defer releaseA()
	defer clientA.CloseIdleConnections()
	clientB, releaseB, _, identityB, err := pool.AcquireWithIdentity(12, 1, "http://bob:two@127.0.0.1:31337")
	if err != nil {
		t.Fatal(err)
	}
	defer releaseB()
	defer clientB.CloseIdleConnections()
	// The existing pool's sanitized key intentionally reuses this transport.
	// The new proof must describe that real transport, not the caller's new URL.
	if clientA == clientB && identityA != identityB {
		t.Fatal("same acquired client reported two different actual proxy identities")
	}
}
