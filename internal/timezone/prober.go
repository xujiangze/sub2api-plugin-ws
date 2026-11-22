package timezone

import (
	"context"
	"crypto/sha256"
	"crypto/tls"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"strings"
	"sync"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/proxyutil"
)

// DefaultProbeURLs 是内置出口时区探测端点顺序：优先对齐 sub2api-bps 的 ip-api，
// 失败或被屏蔽明文 HTTP 时回退 HTTPS 备用源 ipwho.is。
var DefaultProbeURLs = []string{
	"http://ip-api.com/json/?lang=zh-CN",
	"https://ipwho.is/",
}

const (
	defaultProbeTimeout   = 3 * time.Second
	positiveCacheTTL      = 60 * time.Second
	negativeCacheTTL      = 15 * time.Second
	maxCacheEntries       = 512
	maxProbeResponseBytes = 1 << 20 // 1 MiB
	probeUserAgent        = "sub2api-plugin-ws/0.4.1"
)

type cacheEntry struct {
	tz      string
	expires time.Time
}

type inflightProbe struct {
	done chan struct{}
	tz   string
}

// Prober 通过请求实际出口（账号代理、固定代理或直连）识别 IANA 时区。
// 同一出口并发探测合并（singleflight）；合法时区缓存 60s，失败负缓存 15s，
// 上限 512 项。探测超时或失败时返回空串，由调用方保留请求原文。
type Prober struct {
	mu           sync.Mutex
	entries      map[[32]byte]cacheEntry
	inflight     map[[32]byte]*inflightProbe
	now          func() time.Time
	probeTimeout time.Duration
	newClient    func(proxyURL *url.URL, timeout time.Duration) (*http.Client, func(), error)
}

// NewProber 创建出口时区探测器。
func NewProber() *Prober {
	return &Prober{
		entries:      make(map[[32]byte]cacheEntry),
		inflight:     make(map[[32]byte]*inflightProbe),
		now:          time.Now,
		probeTimeout: defaultProbeTimeout,
		newClient:    defaultProbeClient,
	}
}

// Clear 清空缓存（在配置变更调整探测源时调用，避免命中旧探针缓存）。
func (p *Prober) Clear() {
	if p == nil {
		return
	}
	p.mu.Lock()
	p.entries = make(map[[32]byte]cacheEntry)
	p.mu.Unlock()
}

// Resolve 查询给定实际出口的 IANA 时区。命中缓存直接返回；未命中时按
// 完整代理 URL（含轮换代理账密）+ 探针列表合并并发探测。
// 探测上下文独立于单请求取消，调用方取消时立即返回空串且不中断共享探测。
func (p *Prober) Resolve(ctx context.Context, proxyURL *url.URL, probeURLs []string) string {
	if p == nil || ctx.Err() != nil {
		return ""
	}
	urls := effectiveProbeURLs(probeURLs)
	key := cacheKey(proxyURL, urls)

	p.mu.Lock()
	if entry, ok := p.entries[key]; ok && p.now().Before(entry.expires) {
		p.mu.Unlock()
		return entry.tz
	}
	if call, ok := p.inflight[key]; ok {
		p.mu.Unlock()
		return waitInflight(ctx, call)
	}
	call := &inflightProbe{done: make(chan struct{})}
	p.inflight[key] = call
	p.mu.Unlock()

	// 独立于单个请求取消，避免某调用方超时/断开打断同出口其他等待者。
	go func(proxyCopy *url.URL, probeList []string) {
		probeCtx, cancel := context.WithTimeout(context.Background(), p.probeTimeout)
		tz, _ := p.probeSequence(probeCtx, proxyCopy, probeList)
		cancel()

		ttl := negativeCacheTTL
		if tz != "" {
			ttl = positiveCacheTTL
		}
		now := p.now()
		p.mu.Lock()
		if p.entries == nil {
			p.entries = make(map[[32]byte]cacheEntry)
		}
		if len(p.entries) >= maxCacheEntries {
			for k, v := range p.entries {
				if !now.Before(v.expires) {
					delete(p.entries, k)
				}
			}
			if len(p.entries) >= maxCacheEntries {
				for k := range p.entries {
					delete(p.entries, k)
					break
				}
			}
		}
		p.entries[key] = cacheEntry{tz: tz, expires: now.Add(ttl)}
		delete(p.inflight, key)
		call.tz = tz
		close(call.done)
		p.mu.Unlock()
	}(cloneURL(proxyURL), urls)

	return waitInflight(ctx, call)
}

// ProbeDirect 绕过缓存直接执行一次出口时区探测，并返回具体错误原因（供 TestConfig 实测回显）。
func (p *Prober) ProbeDirect(ctx context.Context, proxyURL *url.URL, probeURLs []string) (string, error) {
	if p == nil {
		return "", errors.New("时区探测器未初始化")
	}
	probeCtx, cancel := context.WithTimeout(ctx, p.probeTimeout)
	defer cancel()
	return p.probeSequence(probeCtx, cloneURL(proxyURL), effectiveProbeURLs(probeURLs))
}

func waitInflight(ctx context.Context, call *inflightProbe) string {
	select {
	case <-ctx.Done():
		return ""
	case <-call.done:
		return call.tz
	}
}

func effectiveProbeURLs(custom []string) []string {
	if len(custom) > 0 {
		out := make([]string, len(custom))
		copy(out, custom)
		return out
	}
	out := make([]string, len(DefaultProbeURLs))
	copy(out, DefaultProbeURLs)
	return out
}

func cacheKey(proxyURL *url.URL, urls []string) [32]byte {
	var proxyStr string
	if proxyURL != nil {
		proxyStr = proxyURL.String()
	}
	return sha256.Sum256([]byte(proxyStr + "\x00" + strings.Join(urls, "\n")))
}

func cloneURL(u *url.URL) *url.URL {
	if u == nil {
		return nil
	}
	cp := *u
	if u.User != nil {
		user := *u.User
		cp.User = &user
	}
	return &cp
}

func (p *Prober) probeSequence(ctx context.Context, proxyURL *url.URL, urls []string) (string, error) {
	client, cleanup, err := p.newClient(proxyURL, p.probeTimeout)
	if err != nil {
		return "", err
	}
	defer cleanup()

	var lastErr error
	for i, target := range urls {
		if ctx.Err() != nil {
			if lastErr != nil {
				return "", lastErr
			}
			return "", ctx.Err()
		}
		attemptCtx := ctx
		var cancel context.CancelFunc
		// 多探针时限制非末尾探针的单次预算，防止第一个端口/域名黑洞饿死备用源。
		if left := len(urls) - i; left > 1 {
			if deadline, ok := ctx.Deadline(); ok {
				remaining := time.Until(deadline)
				if remaining > 0 {
					attemptCtx, cancel = context.WithTimeout(ctx, remaining/time.Duration(left))
				}
			}
		}
		tz, err := probeOnce(attemptCtx, client, target)
		if cancel != nil {
			cancel()
		}
		if err == nil && IsAllowed(tz) {
			return tz, nil
		}
		lastErr = err
	}
	if lastErr == nil {
		lastErr = errors.New("未识别到合法的 IANA 时区")
	}
	return "", lastErr
}

func probeOnce(ctx context.Context, client *http.Client, rawURL string) (string, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, rawURL, nil)
	if err != nil {
		return "", err
	}
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", probeUserAgent)

	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return "", fmt.Errorf("探测端点返回 HTTP %d", resp.StatusCode)
	}
	data, err := io.ReadAll(io.LimitReader(resp.Body, maxProbeResponseBytes+1))
	if err != nil {
		return "", err
	}
	if len(data) > maxProbeResponseBytes {
		return "", errors.New("探测响应超过 1 MiB 上限")
	}
	return parseProbeTimezone(data)
}

// parseProbeTimezone 兼容常见 GeoIP JSON 响应：
//   - ip-api.com: {"status":"success","query":"1.2.3.4","timezone":"America/Los_Angeles"}
//   - ipwho.is:   {"success":true,"ip":"1.2.3.4","timezone":{"id":"America/Los_Angeles"}}
//   - ipapi.co / ipinfo.io / 自建接口: {"ip":"1.2.3.4","timezone":"Asia/Tokyo"} 或仅 {"timezone":"Asia/Tokyo"}
//   - time_zone 变体: {"time_zone":"..."} 或 {"time_zone":{"name":"..."|"id":"..."}}
func parseProbeTimezone(body []byte) (string, error) {
	var obj map[string]json.RawMessage
	if err := json.Unmarshal(body, &obj); err != nil || obj == nil {
		return "", errors.New("探测响应不是有效 JSON 对象")
	}
	if status, ok := parseJSONString(obj["status"]); ok {
		lower := strings.ToLower(strings.TrimSpace(status))
		if lower == "fail" || lower == "error" {
			return "", fmt.Errorf("探测端点返回失败状态 %q", status)
		}
	}
	if rawSuccess, ok := obj["success"]; ok {
		var success bool
		if json.Unmarshal(rawSuccess, &success) == nil && !success {
			return "", errors.New("探测端点返回 success=false")
		}
	}
	// 若响应带 ip / query 字段，则必须能解析为合法 IP，防门户劫持/异常占位串。
	for _, field := range []string{"ip", "query"} {
		if ip, ok := parseJSONString(obj[field]); ok && strings.TrimSpace(ip) != "" {
			if net.ParseIP(strings.TrimSpace(ip)) == nil {
				return "", fmt.Errorf("探测响应包含无效 IP %q", ip)
			}
		}
	}
	for _, field := range []string{"timezone", "time_zone"} {
		if tz := extractTimezoneField(obj[field]); tz != "" {
			if !IsAllowed(tz) {
				return "", fmt.Errorf("探测到不在白名单内的时区 %q", tz)
			}
			return tz, nil
		}
	}
	return "", errors.New("探测响应缺少合法的 timezone 字段")
}

func extractTimezoneField(raw json.RawMessage) string {
	if len(raw) == 0 {
		return ""
	}
	if s, ok := parseJSONString(raw); ok {
		return strings.TrimSpace(s)
	}
	var nested map[string]json.RawMessage
	if json.Unmarshal(raw, &nested) != nil || nested == nil {
		return ""
	}
	for _, key := range []string{"id", "name"} {
		if s, ok := parseJSONString(nested[key]); ok && strings.TrimSpace(s) != "" {
			return strings.TrimSpace(s)
		}
	}
	return ""
}

func defaultProbeClient(proxyURL *url.URL, timeout time.Duration) (*http.Client, func(), error) {
	dialer := &net.Dialer{Timeout: timeout, KeepAlive: 15 * time.Second}
	tr := &http.Transport{
		DialContext:         dialer.DialContext,
		TLSClientConfig:     &tls.Config{MinVersion: tls.VersionTLS12},
		TLSHandshakeTimeout: timeout,
		DisableKeepAlives:   true,
	}
	if proxyURL != nil {
		switch strings.ToLower(proxyURL.Scheme) {
		case "http", "https":
			proxyCopy := cloneURL(proxyURL)
			tr.Proxy = http.ProxyURL(proxyCopy)
		case "socks5", "socks5h":
			if err := proxyutil.ConfigureTransportProxyWithDialer(tr, proxyURL, dialer); err != nil {
				return nil, nil, err
			}
		default:
			return nil, nil, fmt.Errorf("不支持的代理协议 %q", proxyURL.Scheme)
		}
	}
	return &http.Client{Transport: tr}, tr.CloseIdleConnections, nil
}
