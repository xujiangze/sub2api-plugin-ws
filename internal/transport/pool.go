// Package transport 实现出站 HTTP 传输池：按「账号 ID × 解析后代理 URL」
// 分桶缓存 *http.Transport，支持 LRU 驱逐与配置热更新。
//
// 逆向还原说明（darwin-arm64，函数区间 0x100518490-0x100519950）：
//   - Pool 为单 atomic.Pointer[state]（整体原子换，state 不可变更 + 内部锁）；
//   - entry 的 client 字段经 48B http.Client 包装 + forwardHTTP 直接调用
//     net/http.(*Client).do 双重确认；
//   - map 键 FormatInt(accountID)+"|"+resolvedProxy（"|" 常量 @0x1005c5e10）；
//   - LRU 驱逐经 sort.Slice 按 lastUsed 排序取最旧空闲者。
//
// 证据见 docs/transport-analysis.md。
package transport

import (
	"context"
	"crypto/sha256"
	"crypto/tls"
	"errors"
	"fmt"
	"net"
	"net/http"
	"net/url"
	"sort"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"golang.org/x/net/http2"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/proxyutil"
)

// Pool 持有当前生效的 state 快照。读路径无锁（原子 load），
// map 变更全部在 state.mu 内完成。
type Pool struct {
	ptr atomic.Pointer[state] // 二进制实例化了 Load/Store/Swap/CAS 四个包装 @0x100519900
}

// state 是一份配置对应的完整传输状态（184 字节）。
type state struct {
	cfg        pluginconfig.Config // +0x000 值拷贝
	mu         sync.Mutex          // +0x0a8
	transports map[string]*entry   // +0x0b0 accountID|proxy → entry
	retired    bool                // guarded by mu; explicit acquisitions cannot repopulate it
}

// entry 是一个分桶的传输实例（32 字节）。
type entry struct {
	client        *http.Client      // +0x00 &http.Client{Transport: tr}（48B 包装对象）
	tr            *http.Transport   // +0x08 驱逐/关闭时对它调 CloseIdleConnections
	lastUsed      atomic.Int64      // +0x10 time.Now().UnixNano()（release-store 写入）
	refs          atomic.Int64      // +0x18 在用计数；0 = 空闲可回收
	proxyIdentity [sha256.Size]byte // 建立 transport 时的真实代理摘要
	retired       atomic.Bool       // close newly idle connections after the final release
}

// newState 构造 state（在 New/Apply 中被内联）。
func newState(cfg pluginconfig.Config) *state {
	s := new(state)
	s.cfg = cfg
	s.transports = make(map[string]*entry)
	return s
}

// New 创建传输池。
func New(cfg pluginconfig.Config) *Pool {
	p := &Pool{}
	p.ptr.Store(newState(cfg))
	return p
}

// Apply 热替换配置：先换新 state，再关闭旧 state 的全部空闲连接。
// 活跃请求继续持有旧 entry 引用，不受影响。
func (p *Pool) Apply(cfg pluginconfig.Config) {
	old := p.ptr.Swap(newState(cfg))
	if old != nil {
		old.closeIdle()
	}
}

// Config 返回当前配置。
func (p *Pool) Config() pluginconfig.Config {
	if s := p.ptr.Load(); s != nil {
		return s.cfg
	}
	return pluginconfig.Default()
}

// Acquire 获取（或创建）账号对应的 HTTP 客户端。
//
// 返回：client、幂等 release（引用计数 -1 并刷新 lastUsed）、
// proxyKey（脱敏代理 URL 或 "direct"，wsbridge 连接身份指纹的分桶输入）、错误。
// maxConnsHint > 0 时每主机连接上限取 max(基线, hint*4)。
func (p *Pool) Acquire(accountID int64, maxConnsHint int32, proxyURL string) (*http.Client, func(), string, error) {
	client, release, key, _, err := p.AcquireWithIdentity(accountID, maxConnsHint, proxyURL)
	return client, release, key, err
}

// AcquireWithIdentity returns a fixed-size digest of the actual proxy selected
// from the same immutable state as the client. It never exposes proxy secrets.
func (p *Pool) AcquireWithIdentity(accountID int64, maxConnsHint int32, proxyURL string) (*http.Client, func(), string, [sha256.Size]byte, error) {
	s := p.ptr.Load()
	if s == nil {
		return nil, nil, "", [sha256.Size]byte{}, errors.New("传输池尚未初始化")
	}
	resolved, sanitized, err := s.cfg.ResolveProxy(proxyURL)
	if err != nil {
		return nil, nil, "", [sha256.Size]byte{}, err
	}
	key := strconv.FormatInt(accountID, 10) + "|" + sanitized
	// Legacy acquisitions keep populating the snapshot they loaded, even after
	// Apply has retired it.
	e, release, err := s.acquireEntry(key, false, egressIdentity(resolved), func() (*http.Transport, error) {
		return buildTransport(resolved, maxConnsHint, s.cfg)
	})
	if err != nil {
		return nil, nil, "", [sha256.Size]byte{}, err
	}
	return e.client, release, sanitized, e.proxyIdentity, nil
}

// maxRouteConnectTimeout caps the TCP connect timeout of explicit-route
// transports. That net.Dialer opens the connection to the route's proxy (it is
// also the SOCKS forward dialer), or to the upstream for direct egress. Explicit
// routes come from Plus proxy pools whose nodes are interchangeable, so an
// unreachable node should fail fast and let the caller try another node rather
// than spend the whole dial_timeout_seconds budget. TLS and WebSocket handshake
// timeouts, and legacy transports, keep using the configured values.
const maxRouteConnectTimeout = 10 * time.Second

// routeConnectTimeout returns the effective explicit-route connect timeout,
// min(dial_timeout_seconds, maxRouteConnectTimeout). A non-positive dial timeout
// would mean no limit at all, so it is capped as well.
func routeConnectTimeout(cfg pluginconfig.Config) time.Duration {
	timeout := time.Duration(cfg.DialTimeoutSeconds) * time.Second
	if timeout <= 0 || timeout > maxRouteConnectTimeout {
		return maxRouteConnectTimeout
	}
	return timeout
}

// AcquireRoute acquires a transport using an explicit proxy/session route and
// the request's transport settings. Unlike AcquireWithIdentity, it does not
// resolve pool-global proxy mode and never buckets by a sanitized proxy URL.
// The returned opaque key partitions both credentials and sessions; identity
// belongs to the actual transport and describes only its proxy, not its session.
// Its TCP connect timeout is capped by routeConnectTimeout.
func (p *Pool) AcquireRoute(accountID int64, maxConnsHint int32, cfg pluginconfig.Config, route Route) (*http.Client, func(), string, [sha256.Size]byte, error) {
	if p == nil {
		return nil, nil, "", [sha256.Size]byte{}, errors.New("传输池尚未初始化")
	}
	s := p.ptr.Load()
	if s == nil {
		return nil, nil, "", [sha256.Size]byte{}, errors.New("传输池尚未初始化")
	}
	// Only connection settings participate here. Request-local cfg is the source
	// of truth even when Apply has already installed a different global snapshot.
	// The connect timeout is keyed by its effective value, the one actually built.
	connectTimeout := routeConnectTimeout(cfg)
	settings := [...]int{cfg.TCPKeepAliveSeconds,
		cfg.TLSHandshakeTimeoutSeconds, cfg.MaxIdleConnections,
		cfg.MaxIdleConnectionsPerHost, cfg.MaxConnectionsPerHost,
		cfg.IdleHTTPConnectionTimeoutSeconds}
	key := strconv.FormatInt(accountID, 10) + "|" + route.Key() +
		fmt.Sprintf("|%s|%v|%t", connectTimeout, settings, cfg.EnableHTTP2)
	// Explicit acquisitions never repopulate a snapshot retired by Apply.
	e, release, err := s.acquireEntry(key, true, route.Identity(), func() (*http.Transport, error) {
		return buildTransportWithConnectTimeout(route.ProxyURL(), maxConnsHint, cfg, connectTimeout)
	})
	if err != nil {
		return nil, nil, "", [sha256.Size]byte{}, err
	}
	return e.client, release, route.Key(), e.proxyIdentity, nil
}

// acquireEntry returns the transport cached under key with one more reference
// and its idempotent release, building one on a miss. It is the cache policy
// shared by all acquisitions: a hit is touched and referenced; a miss evicts the
// least recently used idle entry when the pool-global capacity is reached, then
// builds and inserts a new entry whose identity describes its actual proxy.
//
// guardRetired selects the handling of a snapshot that Apply retired after the
// caller loaded it. Legacy callers pass false and keep caching into it as they
// always did. Explicit routes pass true: the request still gets a transport
// built from its own settings, but it is marked retired instead of repopulating
// the unreachable cache, so it is not limited by that cache's capacity either.
func (s *state) acquireEntry(key string, guardRetired bool, identity [sha256.Size]byte,
	build func() (*http.Transport, error)) (*entry, func(), error) {
	now := time.Now().UnixNano()
	s.mu.Lock()
	defer s.mu.Unlock()
	if e := s.transports[key]; e != nil {
		e.lastUsed.Store(now)
		e.refs.Add(1)
		return e, releaseOnce(e), nil
	}
	retired := guardRetired && s.retired
	// Cache capacity is pool-global policy, not captured connection tuning.
	if !retired && len(s.transports) >= s.cfg.MaxCachedTransports && !s.evictOldestIdleLocked() {
		return nil, nil, errors.New("连接池缓存已满且当前没有可回收连接")
	}
	tr, err := build()
	if err != nil {
		return nil, nil, err
	}
	e := &entry{client: &http.Client{Transport: tr}, tr: tr, proxyIdentity: identity}
	if retired {
		// Let this request finish with its own settings, but never resurrect
		// the retired cache.
		e.retired.Store(true)
	} else {
		s.transports[key] = e
	}
	e.lastUsed.Store(now)
	e.refs.Add(1)
	return e, releaseOnce(e), nil
}

// directIdentity is the egress identity of direct (proxy-less) connections.
var directIdentity = sha256.Sum256([]byte("direct"))

// egressIdentity digests the full proxy URL, including userinfo, or returns
// directIdentity for nil. The digest never exposes proxy secrets.
func egressIdentity(proxyURL *url.URL) [sha256.Size]byte {
	if proxyURL == nil {
		return directIdentity
	}
	return sha256.Sum256([]byte(proxyURL.String()))
}

// releaseOnce 生成幂等的引用释放闭包（Acquire.func1/.func1.1 @0x100519700）。
func releaseOnce(e *entry) func() {
	var once sync.Once
	return func() {
		once.Do(func() {
			e.lastUsed.Store(time.Now().UnixNano())
			if e.refs.Add(-1) == 0 && e.retired.Load() {
				e.tr.CloseIdleConnections()
			}
		})
	}
}

// closeIdle 关闭本 state 全部传输的空闲连接（@0x100519000）。
func (s *state) closeIdle() {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.retired = true
	for _, e := range s.transports {
		e.retired.Store(true)
		e.tr.CloseIdleConnections()
	}
}

// evictOldestIdleLocked 驱逐最旧且空闲（refs==0）的分桶（@0x100519130）。
func (s *state) evictOldestIdleLocked() bool {
	type candidate struct {
		key      string
		lastUsed int64
	}
	candidates := make([]candidate, 0, len(s.transports))
	for k, e := range s.transports {
		if e.refs.Load() == 0 {
			candidates = append(candidates, candidate{key: k, lastUsed: e.lastUsed.Load()})
		}
	}
	if len(candidates) == 0 {
		return false
	}
	sort.Slice(candidates, func(i, j int) bool {
		return candidates[j].lastUsed > candidates[i].lastUsed
	})
	victim := candidates[0].key
	e := s.transports[victim]
	delete(s.transports, victim)
	e.tr.CloseIdleConnections()
	return true
}

// Probe（@0x100518e00）：验证一套配置能否构建出可用传输（TestConfig 用）。
// 抛弃式：构建成功即关闭空闲连接，不产生真实上游流量。
//
// 逆向注记：二进制中 Probe 还接收一个回调接口（itab 两方法，其一返回
// channel 作非阻塞收发）[推测：TestConfig 侧的探活/取消钩子]，其类型
// 定义未在 pclntab 中保留独立名称；此处还原为语义等价的最小实现。
func (p *Pool) Probe(ctx context.Context, cfg pluginconfig.Config) error {
	s := p.ptr.Load()
	if s == nil {
		return errors.New("传输池尚未初始化")
	}
	resolved, _, err := cfg.ResolveProxy("")
	if err != nil {
		return err
	}
	tr, err := buildTransport(resolved, 1, cfg) // hint=1（@0x100518f34 字面 1）
	if err != nil {
		return err
	}
	tr.CloseIdleConnections()
	return nil
}

// buildTransport 构造单个 http.Transport（@0x100519360）。
//
// 代理：http/https 走 tr.Proxy 闭包；socks5/socks5h 走 proxyutil
// （DNS 由代理解析防泄漏），并复用本插件配置的拨号超时与 TCP KeepAlive。
//
// v0.4.0 偏离原版：EnableHTTP2 时不再设置激进的 ReadIdleTimeout/PingTimeout。
// x/net/http2 仅在 ReadIdleTimeout > 0 触发的 PING 超时后执行 closeForLostPing()
// 并报 "http2: client connection lost"；旧版不仅写反了 5s/10s，还在代理链路
// 抖动或等待长推理响应头时误杀整条 H2 连接。保持 ReadIdleTimeout=0 关闭主动
// PING，由 TCP KeepAlive 与请求超时兜底。
func buildTransport(proxyURL *url.URL, maxConnsHint int32, cfg pluginconfig.Config) (*http.Transport, error) {
	return buildTransportWithConnectTimeout(proxyURL, maxConnsHint, cfg,
		time.Duration(cfg.DialTimeoutSeconds)*time.Second)
}

// buildTransportWithConnectTimeout is buildTransport with an explicit TCP connect
// timeout for its net.Dialer, which also dials SOCKS proxies. Every other
// setting, including the TLS handshake timeout, still comes from cfg.
func buildTransportWithConnectTimeout(proxyURL *url.URL, maxConnsHint int32, cfg pluginconfig.Config,
	connectTimeout time.Duration) (*http.Transport, error) {
	dialer := &net.Dialer{
		Timeout:   connectTimeout,
		KeepAlive: time.Duration(cfg.TCPKeepAliveSeconds) * time.Second,
	}
	perHostCap := cfg.MaxConnectionsPerHost
	if maxConnsHint > 0 {
		if hint := int(maxConnsHint) * 4; hint > perHostCap {
			perHostCap = hint
		}
	}

	tr := &http.Transport{
		DialContext:         dialer.DialContext,
		TLSClientConfig:     &tls.Config{MinVersion: tls.VersionTLS12},
		TLSHandshakeTimeout: time.Duration(cfg.TLSHandshakeTimeoutSeconds) * time.Second,
		MaxIdleConns:        cfg.MaxIdleConnections,
		MaxIdleConnsPerHost: cfg.MaxIdleConnectionsPerHost,
		MaxConnsPerHost:     perHostCap,
		IdleConnTimeout:     time.Duration(cfg.IdleHTTPConnectionTimeoutSeconds) * time.Second,
		ForceAttemptHTTP2:   cfg.EnableHTTP2,
	}

	if proxyURL != nil {
		switch strings.ToLower(proxyURL.Scheme) {
		case "http", "https":
			proxyStr := proxyURL.String()
			tr.Proxy = func(*http.Request) (*url.URL, error) {
				return url.Parse(proxyStr)
			}
		case "socks5", "socks5h":
			if err := proxyutil.ConfigureTransportProxyWithDialer(tr, proxyURL, dialer); err != nil {
				return nil, err
			}
		default:
			return nil, fmt.Errorf("不支持的代理协议 %q", proxyURL.Scheme)
		}
	}

	if cfg.EnableHTTP2 {
		if _, err := configureHTTP2(tr); err != nil {
			return nil, err
		}
	}
	return tr, nil
}

// configureHTTP2 为 Transport 启用 HTTP/2 且保持 ReadIdleTimeout=0（关闭主动 PING）。
func configureHTTP2(tr *http.Transport) (*http2.Transport, error) {
	t2, err := http2.ConfigureTransports(tr)
	if err != nil {
		return nil, err
	}
	t2.ReadIdleTimeout = 0
	t2.PingTimeout = 0
	return t2, nil
}
