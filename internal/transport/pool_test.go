package transport

import (
	"context"
	"net"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/proxyutil"
)

func TestConfigureHTTP2DisablesActivePing(t *testing.T) {
	tr := &http.Transport{}
	t2, err := configureHTTP2(tr)
	if err != nil {
		t.Fatalf("configureHTTP2: %v", err)
	}
	if t2.ReadIdleTimeout != 0 {
		t.Fatalf("ReadIdleTimeout 应为 0（关闭主动 PING），得到 %s", t2.ReadIdleTimeout)
	}
	if t2.PingTimeout != 0 {
		t.Fatalf("PingTimeout 应为 0，得到 %s", t2.PingTimeout)
	}
	if tr.Protocols == nil || !tr.Protocols.HTTP2() {
		t.Fatal("configureHTTP2 应启用 HTTP/2 协议")
	}
}

func TestBuildTransportHTTP2Toggle(t *testing.T) {
	srv := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Proto", r.Proto)
		w.WriteHeader(http.StatusOK)
	}))
	srv.EnableHTTP2 = true
	srv.StartTLS()
	defer srv.Close()

	for _, tc := range []struct {
		name      string
		enableH2  bool
		wantProto string
	}{
		{"enable_http2=true 走 HTTP/2", true, "HTTP/2.0"},
		{"enable_http2=false 退回 HTTP/1.1", false, "HTTP/1.1"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cfg := pluginconfig.Default()
			cfg.EnableHTTP2 = tc.enableH2
			tr, err := buildTransport(nil, 1, cfg)
			if err != nil {
				t.Fatalf("buildTransport: %v", err)
			}
			defer tr.CloseIdleConnections()
			if tr.ForceAttemptHTTP2 != tc.enableH2 {
				t.Fatalf("ForceAttemptHTTP2=%v，期望 %v", tr.ForceAttemptHTTP2, tc.enableH2)
			}
			// 信任测试服务器的自签证书，保持 buildTransport 已配好的 NextProtos。
			tr.TLSClientConfig.RootCAs = srv.Client().Transport.(*http.Transport).TLSClientConfig.RootCAs

			client := &http.Client{Transport: tr}
			resp, err := client.Get(srv.URL)
			if err != nil {
				t.Fatalf("GET: %v", err)
			}
			resp.Body.Close()
			if got := resp.Header.Get("X-Proto"); got != tc.wantProto {
				t.Fatalf("协商协议 %q，期望 %q", got, tc.wantProto)
			}
		})
	}
}

type recordingForwardDialer struct {
	called bool
	addr   string
}

func (d *recordingForwardDialer) Dial(network, addr string) (net.Conn, error) {
	d.called = true
	d.addr = addr
	return nil, context.DeadlineExceeded
}

func TestSOCKS5UsesCustomForwardDialer(t *testing.T) {
	proxyURL, err := url.Parse("socks5h://127.0.0.1:1080")
	if err != nil {
		t.Fatal(err)
	}
	fwd := &recordingForwardDialer{}
	tr := &http.Transport{}
	if err := proxyutil.ConfigureTransportProxyWithDialer(tr, proxyURL, fwd); err != nil {
		t.Fatalf("ConfigureTransportProxyWithDialer: %v", err)
	}
	if tr.DialContext == nil {
		t.Fatal("SOCKS5 应设置 DialContext")
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	_, _ = tr.DialContext(ctx, "tcp", "example.com:443")
	if !fwd.called || fwd.addr != "127.0.0.1:1080" {
		t.Fatalf("SOCKS5 应使用调用方传入的 forward dialer 拨号代理，got called=%v addr=%q", fwd.called, fwd.addr)
	}
}

func TestPoolEvictAndApply(t *testing.T) {
	cfg := pluginconfig.Default()
	cfg.MaxCachedTransports = 2
	p := New(cfg)

	_, rel1, key1, err := p.Acquire(1, 1, "")
	if err != nil || key1 != "direct" {
		t.Fatalf("Acquire 1: key=%q err=%v", key1, err)
	}
	rel1()

	_, rel2, _, err := p.Acquire(2, 1, "")
	if err != nil {
		t.Fatalf("Acquire 2: %v", err)
	}
	defer rel2()

	// 桶 1 已空闲，桶 3 应触发 LRU 驱逐桶 1。
	c3, rel3, _, err := p.Acquire(3, 1, "")
	if err != nil {
		t.Fatalf("Acquire 3: %v", err)
	}
	defer rel3()
	if c3 == nil {
		t.Fatal("client 不应为空")
	}

	// 热更新切换新 state，不影响旧 client 引用。
	next := cfg
	next.EnableHTTP2 = false
	p.Apply(next)
	if p.Config().EnableHTTP2 {
		t.Fatal("Apply 后配置未生效")
	}
}

func TestRouteConnectTimeoutIsCappedForPoolFailover(t *testing.T) {
	for _, tc := range []struct {
		dialSeconds int
		want        time.Duration
	}{
		{30, 10 * time.Second},
		{10, 10 * time.Second},
		{5, 5 * time.Second},
		{0, 10 * time.Second},
	} {
		cfg := pluginconfig.Default()
		cfg.DialTimeoutSeconds = tc.dialSeconds
		if got := routeConnectTimeout(cfg); got != tc.want {
			t.Errorf("dial_timeout_seconds=%d: route connect timeout %v, want %v", tc.dialSeconds, got, tc.want)
		}
	}
}
