package transport

import (
	"crypto/sha256"
	"testing"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

func TestAcquireIdentityBelongsToAcquiredConfiguration(t *testing.T) {
	cfg := pluginconfig.Default()
	cfg.ProxyMode = "fixed"
	cfg.FixedProxyURL = "http://user:secret-a@127.0.0.1:31337"
	pool := New(cfg)
	clientA, releaseA, _, identityA, err := pool.AcquireWithIdentity(12, 1, "")
	if err != nil {
		t.Fatal(err)
	}
	defer releaseA()
	defer clientA.CloseIdleConnections()
	cfg.FixedProxyURL = "http://user:secret-b@127.0.0.1:31338"
	pool.Apply(cfg)
	clientB, releaseB, _, identityB, err := pool.AcquireWithIdentity(12, 1, "")
	if err != nil {
		t.Fatal(err)
	}
	defer releaseB()
	defer clientB.CloseIdleConnections()
	if identityA == identityB || identityA == ([sha256.Size]byte{}) || identityB == ([sha256.Size]byte{}) {
		t.Fatal("actual proxy identity must change with the acquired transport")
	}
	if clientA == clientB {
		t.Fatal("new configuration unexpectedly reused the old client")
	}
}
