// Package wsbridge 实现上游 WebSocket 连接池。
//
// 逆向还原说明（darwin-arm64 二进制，函数区间 0x100525730-0x100527c90）：
//   - Pool/conn/Lease 结构体布局从字段偏移反推（详见 docs/wsbridge-analysis.md）；
//   - connectionKey 的 9 个身份头、SHA-256 指纹、key 拼接格式均有地址级证据；
//   - Acquire 三级决策（粘性 → MRU 空闲 → 新拨号）从控制流完整还原；
//   - 所有摘除路径幂等（removed 标志），关闭连接一律在锁外执行。
package wsbridge

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"maps"
	"net/http"
	"slices"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/coder/websocket"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
)

// connHeaders 是严格匹配的握手身份头。下划线会话头与连字符头是
// 不同的 HTTP 字段；路由提示另由 RequestScope 检查省略兼容性。
var connHeaders = [...]string{
	"Authorization",
	"Chatgpt-Account-Id",
	"Session-Id",
	"Conversation-Id",
	"Session_id",
	"Conversation_id",
	"Thread-Id",
	"X-Codex-Installation-Id",
	"X-Codex-Window-Id",
	"User-Agent",
	"Originator",
	"Openai-Beta",
}

// conn 保存 WS 与连接身份；标注的原版偏移仅用于对照逆向记录。
type conn struct {
	ws   *websocket.Conn // +0x00
	key  string          // +0x08/+0x10 connectionKey
	acct int64           // +0x18 账号 ID（stickyKey 用）

	inUse     bool      // +0x20 取出时置位，归还时清除
	removed   bool      // +0x21 幂等摘除标志
	idleSince time.Time // +0x28 归还时间（过期判定与 LRU 裁剪依据）

	stickyKeys      map[string]struct{} // +0x40 反向索引：本连接承接的粘性 key
	stickyPartition string              // empty for legacy; opaque route/session key otherwise
	baseKey         string
	scope           RequestScope
	proxyIdentity   [sha256.Size]byte
	redirected      bool

	tzMu sync.Mutex
	tz   string // 连接钉定时区（ADR-0002：建连或首帧补探确定后贯穿本连接生命周期）
}

// pendingDial is a request-local generation marker, guarded by Pool.mu. Once
// retired it stays retired, including across disable/re-enable configuration ABA.
// Only in-flight explicit dials are retained in Pool.dialing.
type pendingDial struct {
	acct    int64
	retired bool
}

// Pool 是按连接身份指纹分桶的 WebSocket 连接池。
type Pool struct {
	mu        sync.Mutex                // +0x00
	cfg       pluginconfig.Config       // +0x08 .. +0xaf（内嵌 168 字节值拷贝）
	transport *transport.Pool           // +0xb0 出站 HTTP 传输池（WS 拨号复用其代理）
	idle      map[string][]*conn        // +0xb8 connectionKey → 空闲连接（尾部为最近归还）
	sticky    map[string]*conn          // +0xc0 stickyKey → 连接（会话亲和）
	all       map[*conn]struct{}        // +0xc8 全量簿记（过期清理遍历用）
	dialing   map[*pendingDial]struct{} // explicit dials awaiting registration
}

// Lease 是一次连接租用。Release 与 MarkBroken 共用 once，先到者生效。
type Lease struct {
	pool *Pool     // +0x00
	c    *conn     // +0x08
	once sync.Once // +0x10
}

// New 创建连接池。
func New(cfg pluginconfig.Config, tp *transport.Pool) *Pool {
	return &Pool{
		cfg:       cfg,
		transport: tp,
		idle:      make(map[string][]*conn),
		sticky:    make(map[string]*conn),
		all:       make(map[*conn]struct{}),
		dialing:   make(map[*pendingDial]struct{}),
	}
}

// config 读取当前配置快照（与 Apply 互斥，@0x1005267c0）。
func (p *Pool) config() pluginconfig.Config {
	p.mu.Lock()
	defer p.mu.Unlock()
	return p.cfg
}

// Apply 热替换配置（原版 @0x100525730 无条件关闭全部连接，含在用连接）。
//
// v0.3.7 偏离原版：宿主保存与测试配置都会调用 ApplyConfig，不能借此切断
// 进行中的响应。拨号设置变化或关闭 WS 时退役全部连接，否则只退役不再
// 允许 WS 的账号的连接；保留的连接按新上限裁剪、按新空闲超时清理。
// 退役的空闲连接在后台关闭，在用连接跑完当前响应、归还时关闭。
// 不做网络 I/O，调用方可以持锁调用。
//
// v0.4.3：显式路由（Plus 池）连接的出口由路由自身决定，全局代理模式变化
// 不退役它们；只有关闭 WS、固化进连接的设置变化或账号不再允许时才退役。
func (p *Pool) Apply(cfg pluginconfig.Config) {
	p.mu.Lock()
	retireLegacy := !cfg.WebSocketEnabled || dialSettingsChanged(p.cfg, cfg)
	retireRoutes := !cfg.WebSocketEnabled || routeConfigIdentity(p.cfg) != routeConfigIdentity(cfg)
	for dial := range p.dialing {
		if retireRoutes || !cfg.WSAccountAllowed(dial.acct) {
			dial.retired = true
		}
	}
	p.cfg = cfg
	var idle []*conn
	for c := range p.all {
		retire := retireLegacy
		if c.stickyPartition != "" {
			retire = retireRoutes
		}
		if !retire && cfg.WSAccountAllowed(c.acct) {
			continue
		}
		p.removeLocked(c)
		if !c.inUse {
			idle = append(idle, c)
		}
	}
	for key := range p.idle {
		p.pruneKeyLocked(key)
	}
	p.cleanupExpiredLocked(time.Now())
	p.pruneRoutesLocked()
	p.mu.Unlock()
	for _, c := range idle {
		go closeConn(c.ws)
	}
}

// dialSettingsChanged 报告拨号、握手时固化进连接的设置是否变化；这些设置
// 无法在已建立的连接上更新。拨号超时、TLS 握手超时只影响新拨号，不在此列。
func dialSettingsChanged(old, cfg pluginconfig.Config) bool {
	return old.ProxyMode != cfg.ProxyMode ||
		old.FixedProxyURL != cfg.FixedProxyURL ||
		old.TCPKeepAliveSeconds != cfg.TCPKeepAliveSeconds ||
		old.MaxWebSocketMessageBytes != cfg.MaxWebSocketMessageBytes ||
		!maps.Equal(old.ExtraHeaders, cfg.ExtraHeaders) ||
		old.RequestTimezoneMode != cfg.RequestTimezoneMode ||
		old.FixedRequestTimezone != cfg.FixedRequestTimezone ||
		!slices.Equal(old.RequestTimezoneProbeURLs, cfg.RequestTimezoneProbeURLs)
}

// BeforeDialFunc 仅在新建 WS 连接拨号前执行，用于按实际出口改写握手头并返回
// 要钉定在该连接上的时区。命中粘性或空闲池复用时不调用。
type BeforeDialFunc func(ctx context.Context, header http.Header) string

// DialError 是 WebSocket 握手失败。StatusCode 为上游返回的 HTTP 状态码；
// 未收到任何 HTTP 响应（代理、网络或 TLS 失败、拨号超时）时为 0。
type DialError struct {
	Err        error
	StatusCode int
}

func (e *DialError) Error() string { return e.Err.Error() }
func (e *DialError) Unwrap() error { return e.Err }

// EgressFailure 报告失败是否出在出口一侧：没有收到上游的 HTTP 响应，或代理
// 要求认证（407）。上游拒绝握手说明出口可用。
func (e *DialError) EgressFailure() bool {
	return e.StatusCode == 0 || e.StatusCode == http.StatusProxyAuthRequired
}

// Acquire 租用一条上游连接（@0x100525ab0）。
//
// 三级决策：
//  1. 会话粘性：prevResponseID 命中 sticky 索引，且连接身份 key 未漂移；
//  2. 空闲复用：同 connectionKey 的空闲池取最近归还者（MRU）；
//  3. 新拨号：经 transport 池的代理配置建立 WebSocket。
//
// 第二返回值为新拨号时的 WS 握手响应头（复用连接时为 nil），供上层
// 透传给宿主作为响应头基底。
// concurrency 为宿主下发的账号并发上限提示（ForwardRequestStart.
// account_concurrency），透传给 transport 池作每主机连接数下限参考。
// prevResponseID 为请求体中的 previous_response_id——上游把会话状态留在
// 创建该 response 的连接上，因此续聊必须路由回同一条连接。
// requestScope 隔离模型、缓存与子线程；精确 previous 命中可继承省略字段，
// 显式冲突的字段仍须拒绝。
func (p *Pool) Acquire(ctx context.Context, rawURL string, header http.Header,
	accountID int64, concurrency int32, proxyURL, prevResponseID string, requestScope RequestScope) (*Lease, http.Header, error) {
	return p.AcquireWithBeforeDial(ctx, rawURL, header, accountID, concurrency, proxyURL, prevResponseID, requestScope, nil)
}

// AcquireWithBeforeDial 与 Acquire 相同，但允许在新拨号前注入握手钩子并钉定连接时区。
func (p *Pool) AcquireWithBeforeDial(ctx context.Context, rawURL string, header http.Header,
	accountID int64, concurrency int32, proxyURL, prevResponseID string, requestScope RequestScope,
	beforeDial BeforeDialFunc) (*Lease, http.Header, error) {

	if p == nil || p.transport == nil {
		return nil, nil, errors.New("WebSocket 连接池未初始化")
	}
	httpClient, releaseTransport, proxyKey, proxyIdentity, err := p.transport.AcquireWithIdentity(accountID, concurrency, proxyURL)
	if err != nil {
		return nil, nil, err
	}
	defer releaseTransport()
	return p.acquire(ctx, rawURL, header, accountID, prevResponseID, requestScope, beforeDial,
		httpClient, proxyKey, proxyIdentity, nil)
}

// AcquireRoute is the explicit, request-local counterpart of AcquireWithBeforeDial.
// It uses cfg for transport tuning and dialing and route for proxy/session
// selection, regardless of pool-global proxy mode. Keep both snapshots for HTTP
// fallback and capture route.ProxyURL() in beforeDial for actual-egress probes.
func (p *Pool) AcquireRoute(ctx context.Context, rawURL string, header http.Header,
	accountID int64, concurrency int32, prevResponseID string, requestScope RequestScope,
	beforeDial BeforeDialFunc, cfg pluginconfig.Config, route transport.Route) (*Lease, http.Header, error) {
	if p == nil || p.transport == nil {
		return nil, nil, errors.New("WebSocket 连接池未初始化")
	}
	httpClient, releaseTransport, proxyKey, proxyIdentity, err := p.transport.AcquireRoute(accountID, concurrency, cfg, route)
	if err != nil {
		return nil, nil, err
	}
	defer releaseTransport()
	return p.acquire(ctx, rawURL, header, accountID, prevResponseID, requestScope, beforeDial,
		httpClient, proxyKey, proxyIdentity, &cfg)
}

func (p *Pool) acquire(ctx context.Context, rawURL string, header http.Header,
	accountID int64, prevResponseID string, requestScope RequestScope, beforeDial BeforeDialFunc,
	httpClient *http.Client, proxyKey string, proxyIdentity [sha256.Size]byte,
	requestConfig *pluginconfig.Config) (*Lease, http.Header, error) {
	var stickyPartition string
	var requestConfigID [sha256.Size]byte
	if requestConfig != nil {
		requestConfigID = routeConfigIdentity(*requestConfig)
		proxyKey += "|cfg:" + hex.EncodeToString(requestConfigID[:])
		stickyPartition = proxyKey
	}
	requestScope = requestScope.withRoutingHint(header.Values("X-Codex-Routing-Hint"))
	baseKey := connectionBaseKey(rawURL, proxyKey, accountID, header)
	key := scopedConnectionKey(baseKey, requestScope)

	p.mu.Lock()
	retired := requestConfig != nil && (requestConfigID != routeConfigIdentity(p.cfg) ||
		!p.cfg.WebSocketEnabled || !p.cfg.WSAccountAllowed(accountID))
	p.cleanupExpiredLocked(time.Now())

	// ---- 路径 1：会话粘性命中 ----
	if !retired && prevResponseID != "" {
		sk := routeStickyKey(accountID, stickyPartition, prevResponseID)
		if c, ok := p.sticky[sk]; ok &&
			!c.inUse && !c.removed && c.baseKey == baseKey && requestScope.compatibleWith(c.scope) {
			c.inUse = true
			p.checkoutLocked(c)
			p.mu.Unlock()
			return &Lease{pool: p, c: c}, nil, nil
		}
	}

	// ---- 路径 2：空闲复用（MRU）----
	if idle := p.idle[key]; !retired && len(idle) > 0 {
		c := idle[len(idle)-1]
		c.inUse = true
		p.checkoutLocked(c)
		p.mu.Unlock()
		return &Lease{pool: p, c: c}, nil, nil
	}
	var dial *pendingDial
	if requestConfig != nil {
		dial = &pendingDial{acct: accountID, retired: retired}
		p.dialing[dial] = struct{}{}
	}
	p.mu.Unlock()
	if dial != nil {
		defer func() {
			p.mu.Lock()
			delete(p.dialing, dial)
			p.mu.Unlock()
		}()
	}

	// ---- 路径 3：新拨号 ----
	var cfg pluginconfig.Config
	if requestConfig != nil {
		cfg = *requestConfig
	} else {
		cfg = p.config()
	}
	hdr := make(http.Header, len(header))
	for k, vv := range header {
		hdr[k] = append([]string(nil), vv...)
	}
	var pinnedTZ string
	if beforeDial != nil {
		pinnedTZ = beforeDial(ctx, hdr)
	}

	dialCtx, cancel := context.WithTimeout(ctx, time.Duration(cfg.DialTimeoutSeconds)*time.Second)
	defer cancel()

	wsConn, resp, err := websocket.Dial(dialCtx, rawURL, &websocket.DialOptions{
		HTTPClient:      httpClient,
		HTTPHeader:      hdr,
		CompressionMode: websocket.CompressionNoContextTakeover, // @0x100526188 stur #1 → DialOptions+0x38
	})
	if err != nil {
		dialErr := &DialError{Err: err}
		if resp != nil {
			dialErr.StatusCode = resp.StatusCode
		}
		return nil, nil, dialErr
	}
	wsConn.SetReadLimit(cfg.MaxWebSocketMessageBytes) // @0x10052622c 原子写 readLimit

	var handshake http.Header
	if resp != nil && len(resp.Header) > 0 {
		handshake = make(http.Header, len(resp.Header))
		for k, vv := range resp.Header {
			handshake[k] = append([]string(nil), vv...)
		}
	}

	c := &conn{
		ws:              wsConn,
		key:             key,
		acct:            accountID,
		inUse:           true,
		idleSince:       time.Now(),
		stickyKeys:      make(map[string]struct{}),
		stickyPartition: stickyPartition,
		baseKey:         baseKey,
		scope:           requestScope,
		tz:              pinnedTZ,
		proxyIdentity:   proxyIdentity,
		redirected:      resp == nil || resp.Request == nil || resp.Request.Response != nil,
	}
	p.mu.Lock()
	if dial != nil && dial.retired {
		// This request may finish on its captured route/settings, but an actual
		// retirement while dialing must not resurrect its old generation.
		c.removed = true
	} else {
		p.all[c] = struct{}{}
	}
	p.mu.Unlock()
	return &Lease{pool: p, c: c}, handshake, nil
}

// routeConfigIdentity hashes only settings fixed into an established WebSocket.
// New-dial-only timeouts and HTTP cache tuning must not break sticky reuse;
// AcquireRoute still supplies the captured config when a new transport is needed.
// Global proxy mode and Plus pool definitions cannot select egress or force a
// different session here; those are already captured by Route.
func routeConfigIdentity(cfg pluginconfig.Config) [sha256.Size]byte {
	dialConfig := pluginconfig.Config{
		TCPKeepAliveSeconds:      cfg.TCPKeepAliveSeconds,
		MaxWebSocketMessageBytes: cfg.MaxWebSocketMessageBytes,
		ExtraHeaders:             cfg.ExtraHeaders,
		RequestTimezoneMode:      cfg.RequestTimezoneMode,
		FixedRequestTimezone:     cfg.FixedRequestTimezone,
		RequestTimezoneProbeURLs: cfg.RequestTimezoneProbeURLs,
	}
	if len(dialConfig.ExtraHeaders) == 0 {
		dialConfig.ExtraHeaders = nil
	}
	if len(dialConfig.RequestTimezoneProbeURLs) == 0 {
		dialConfig.RequestTimezoneProbeURLs = nil
	}
	// Config contains only JSON-serializable settings, and json.Marshal sorts
	// map keys, so equivalent header maps produce a stable digest.
	encoded, _ := json.Marshal(dialConfig)
	return sha256.Sum256(encoded)
}

// checkoutLocked 从空闲簿记中切除连接（被内联进 Acquire 的两处 checkout 段）。
func (p *Pool) checkoutLocked(c *conn) {
	idle := p.idle[c.key]
	for i, x := range idle {
		if x == c {
			idle = append(idle[:i], idle[i+1:]...)
			break
		}
	}
	if len(idle) == 0 {
		delete(p.idle, c.key)
	} else {
		p.idle[c.key] = idle
	}
}

// cleanupExpiredLocked 清理超时空闲连接（@0x100526900）。仅在 Acquire 入口
// 惰性触发，无后台定时器。关闭在锁外以 goroutine 执行。
func (p *Pool) cleanupExpiredLocked(now time.Time) {
	timeout := time.Duration(p.cfg.IdleWebSocketTimeoutSeconds) * time.Second
	if timeout <= 0 {
		return
	}
	var expired []*conn
	for c := range p.all {
		if c.inUse || c.removed {
			continue
		}
		if now.Sub(c.idleSince) > timeout {
			expired = append(expired, c)
		}
	}
	for _, c := range expired {
		p.removeLocked(c)
		go closeConn(c.ws)
	}
}

// removeLocked 幂等摘除连接簿记（不关连接本身，@0x100526bc0）。
func (p *Pool) removeLocked(c *conn) {
	if c == nil || c.removed {
		return
	}
	c.removed = true
	delete(p.all, c)
	if idle, ok := p.idle[c.key]; ok {
		for i := len(idle) - 1; i >= 0; i-- {
			if idle[i] == c {
				idle = append(idle[:i], idle[i+1:]...)
				break
			}
		}
		if len(idle) == 0 {
			delete(p.idle, c.key)
		} else {
			p.idle[c.key] = idle
		}
	}
	for sk := range c.stickyKeys {
		if cur, ok := p.sticky[sk]; ok && cur == c {
			delete(p.sticky, sk)
		}
	}
}

// release 归还连接（@0x100526e40）。已退役、broken 或不保留空闲连接时摘除并
// 关闭；否则进入空闲池并（若有 sticky）登记粘性索引，随后立即裁剪该 key 的
// 超额空闲。
//
// v0.3.7 偏离原版：关闭改在后台执行。调用方随后才向宿主发送 End 帧或回退
// HTTP，关闭握手最长可等 10 秒，不能挡在它们前面。
func (p *Pool) release(c *conn, sticky string, broken bool) {
	if p == nil || c == nil {
		return
	}
	p.mu.Lock()
	if c.removed || broken || p.cfg.MaxIdleWebSocketsPerAccount <= 0 {
		p.removeLocked(c)
		p.mu.Unlock()
		go closeConn(c.ws)
		return
	}
	c.inUse = false
	c.idleSince = time.Now()
	p.idle[c.key] = append(p.idle[c.key], c)
	if sk := strings.TrimSpace(sticky); sk != "" {
		key := routeStickyKey(c.acct, c.stickyPartition, sk)
		p.sticky[key] = c
		c.stickyKeys[key] = struct{}{}
	}
	p.pruneKeyLocked(c.key)
	if c.stickyPartition != "" {
		p.pruneRoutesLocked()
	}
	p.mu.Unlock()
}

// pruneRoutesLocked bounds the total idle connections of explicit routes by
// MaxCachedTransports, closing the least recently idle first. Each route's own
// bucket keeps the per-key limit of pruneKeyLocked, so sessions of one account
// never evict each other's sticky connections. Active streams are untouched.
func (p *Pool) pruneRoutesLocked() {
	var idle []*conn
	for c := range p.all {
		if c.stickyPartition != "" && !c.inUse && !c.removed {
			idle = append(idle, c)
		}
	}
	if len(idle) <= p.cfg.MaxCachedTransports {
		return
	}
	sort.Slice(idle, func(i, j int) bool { return idle[i].idleSince.After(idle[j].idleSince) })
	for _, c := range idle[min(max(p.cfg.MaxCachedTransports, 0), len(idle)):] {
		p.removeLocked(c)
		go closeConn(c.ws)
	}
}

// pruneKeyLocked 把同一 key 的空闲连接裁剪到上限以内，裁最久空闲者
// （@0x1005271a0，sort.Slice 按 idleSince 升序取头部 excess 个）。
func (p *Pool) pruneKeyLocked(key string) {
	idle := p.idle[key]
	max := p.cfg.MaxIdleWebSocketsPerAccount
	if int64(len(idle)) <= int64(max) {
		return
	}
	excess := len(idle) - int(max)
	sorted := append([]*conn(nil), idle...)
	sort.Slice(sorted, func(i, j int) bool {
		return sorted[i].idleSince.Before(sorted[j].idleSince)
	})
	for _, c := range sorted[:excess] {
		p.removeLocked(c)
		go closeConn(c.ws)
	}
}

// Write 发送一条文本消息（@0x100527380）。
func (l *Lease) Write(ctx context.Context, data []byte) error {
	if l == nil || l.c == nil || l.c.ws == nil {
		return errors.New("WebSocket 连接为空")
	}
	return l.c.ws.Write(ctx, websocket.MessageText, data)
}

// Read 读取一条上游消息（@0x100527440）。只接受文本/二进制帧。
func (l *Lease) Read(ctx context.Context) ([]byte, error) {
	if l == nil || l.c == nil || l.c.ws == nil {
		return nil, errors.New("WebSocket 连接为空")
	}
	typ, data, err := l.c.ws.Read(ctx)
	if err != nil {
		return nil, err
	}
	if typ != websocket.MessageText && typ != websocket.MessageBinary {
		return nil, errors.New("上游返回未知 WebSocket 帧")
	}
	return data, nil
}

// Release 归还连接；sticky 为本次会话粘性 key（可为空）。幂等。
func (l *Lease) Release(sticky string) {
	if l == nil {
		return
	}
	l.once.Do(func() {
		l.pool.release(l.c, sticky, false)
	})
}

// MarkBroken 标记连接损坏：摘除并关闭，不再复用。幂等，与 Release 互斥。
func (l *Lease) MarkBroken() {
	if l == nil {
		return
	}
	l.once.Do(func() {
		l.pool.release(l.c, "", true)
	})
}

// ProxyIdentity belongs to the actual transport that created this connection.
func (l *Lease) ProxyIdentity() [sha256.Size]byte {
	if l == nil || l.c == nil {
		return [sha256.Size]byte{}
	}
	return l.c.proxyIdentity
}

// Redirected connections cannot prove a response chain at the original URL.
func (l *Lease) Redirected() bool {
	return l == nil || l.c == nil || l.c.redirected
}

// Timezone 返回本连接已钉定的时区；未钉定时返回空串。
func (l *Lease) Timezone() string {
	if l == nil || l.c == nil {
		return ""
	}
	l.c.tzMu.Lock()
	defer l.c.tzMu.Unlock()
	return l.c.tz
}

// PinTimezone 将时区钉定在本连接上（仅当尚未钉定时生效，保证连接生命周期内恒定）。
// 返回最终生效的钉定时区。
func (l *Lease) PinTimezone(tz string) string {
	if l == nil || l.c == nil {
		return ""
	}
	l.c.tzMu.Lock()
	defer l.c.tzMu.Unlock()
	if l.c.tz == "" && tz != "" {
		l.c.tz = tz
	}
	return l.c.tz
}

// connectionKey 的身份头使用长度前缀编码，稳定请求字段和路由提示
// 使用摘要；不同账号、代理和上游地址各自分桶。
func connectionKey(rawURL, proxyKey string, accountID int64, header http.Header, requestScope RequestScope) string {
	requestScope = requestScope.withRoutingHint(header.Values("X-Codex-Routing-Hint"))
	return scopedConnectionKey(connectionBaseKey(rawURL, proxyKey, accountID, header), requestScope)
}

func connectionBaseKey(rawURL, proxyKey string, accountID int64, header http.Header) string {
	h := sha256.New()
	for _, name := range connHeaders {
		for _, value := range header.Values(name) {
			v := strings.TrimSpace(value)
			h.Write([]byte(strings.ToLower(name) + ":" + strconv.Itoa(len(v)) + ":" + v + "\n"))
		}
	}
	sum := hex.EncodeToString(h.Sum(nil))
	return strconv.FormatInt(accountID, 10) + "|" + proxyKey + "|" + rawURL + "|" + sum
}

func scopedConnectionKey(baseKey string, scope RequestScope) string {
	if scope == (RequestScope{}) {
		return baseKey
	}
	h := sha256.New()
	for _, field := range scope.fields {
		h.Write(field[:])
	}
	h.Write(scope.routing.digest[:])
	return baseKey + "|" + hex.EncodeToString(h.Sum(nil))
}

// stickyKey 生成会话粘性 key（@0x100527980）。
func stickyKey(accountID int64, responseID string) string {
	return strconv.FormatInt(accountID, 10) + "|" + strings.TrimSpace(responseID)
}

func routeStickyKey(accountID int64, partition, responseID string) string {
	if partition == "" {
		return stickyKey(accountID, responseID)
	}
	return strconv.FormatInt(accountID, 10) + "|" + partition + "|" + strings.TrimSpace(responseID)
}

// closeConn 优雅关闭（1000）后立即关闭底层连接（@0x100527a10）。
func closeConn(ws *websocket.Conn) {
	if ws == nil {
		return
	}
	ws.Close(websocket.StatusCode(1000), "")
	ws.CloseNow()
}
