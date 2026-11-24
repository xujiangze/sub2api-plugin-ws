// Package pluginconfig 定义并解析插件的配置。
//
// 逆向还原说明：
//   - Config 的字段名、json tag、偏移、默认值直接取自二进制内 Go 反射类型
//     元数据（darwin-arm64 @0x100c6b758，size=0xa8），属精确还原；
//   - 校验规则与错误文案取自 Config.Validate 反汇编（@0x100513200）；
//   - rawConfig 的指针字段布局取自 applyRaw（@0x100513000）的逐槽位读写。
//
// 证据细节见 docs/pluginconfig-analysis.md。
package pluginconfig

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/textproto"
	"net/url"
	"slices"
	"strings"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/timezone"
)

// Config 是插件的完整配置。默认值见 Default。
//
// 字段顺序与二进制布局一一对应（bool 两个打包在 +0x00/+0x01，
// 数值 8 字节对齐，字符串与 map 各占 16/8 字节，总大小 0xa8=168）。
type Config struct {
	WebSocketEnabled             bool `json:"websocket_enabled"`                // +0x00
	HTTPFallbackBeforeFirstEvent bool `json:"http_fallback_before_first_event"` // +0x01

	DialTimeoutSeconds          int   `json:"dial_timeout_seconds"`            // +0x08
	FirstEventTimeoutSeconds    int   `json:"first_event_timeout_seconds"`     // +0x10
	EventReadTimeoutSeconds     int   `json:"event_read_timeout_seconds"`      // +0x18
	IdleWebSocketTimeoutSeconds int   `json:"idle_websocket_timeout_seconds"`  // +0x20
	MaxIdleWebSocketsPerAccount int   `json:"max_idle_websockets_per_account"` // +0x28
	MaxWebSocketMessageBytes    int64 `json:"max_websocket_message_bytes"`     // +0x30
	MaxRequestBodyBytes         int64 `json:"max_request_body_bytes"`          // +0x38

	MaxCachedTransports              int  `json:"max_cached_transports"`                // +0x40
	MaxIdleConnections               int  `json:"max_idle_connections"`                 // +0x48
	MaxIdleConnectionsPerHost        int  `json:"max_idle_connections_per_host"`        // +0x50
	MaxConnectionsPerHost            int  `json:"max_connections_per_host"`             // +0x58
	IdleHTTPConnectionTimeoutSeconds int  `json:"idle_http_connection_timeout_seconds"` // +0x60
	TLSHandshakeTimeoutSeconds       int  `json:"tls_handshake_timeout_seconds"`        // +0x68
	TCPKeepAliveSeconds              int  `json:"tcp_keep_alive_seconds"`               // +0x70
	EnableHTTP2                      bool `json:"enable_http2"`                         // +0x78

	ProxyMode     string            `json:"proxy_mode"`      // +0x80
	FixedProxyURL string            `json:"fixed_proxy_url"` // +0x90
	ExtraHeaders  map[string]string `json:"extra_headers"`   // +0xa0

	// 以下为 v0.3.0 本分支扩展（ADR-0001），不属于原版二进制布局：
	// 账号级 WS 开关在插件层实现，见 eligibleForWebSocket 的调用方。
	WebSocketScope    string  `json:"websocket_scope"`    // "all" | "allowlist" | "denylist"
	WebSocketAccounts []int64 `json:"websocket_accounts"` // allowlist 模式下允许、denylist 模式下排除 WS 的宿主账号 ID

	// 以下为 v0.4.0 本分支扩展（ADR-0002）：插件侧「请求时区绑定」。
	RequestTimezoneMode      string   `json:"request_timezone_mode"`       // "off" | "egress_auto" | "fixed"
	FixedRequestTimezone     string   `json:"fixed_request_timezone"`      // fixed 模式必填，须在 463 项 IANA 白名单内
	RequestTimezoneProbeURLs []string `json:"request_timezone_probe_urls"` // egress_auto 模式可选自定义探测 URL（留空用内置源）

	// 仅对 gpt-6.2-sol、gpt-6.2-astra 的已知默认指令全文启用缓存修复，默认关闭。
	GPT62CacheDefaultInstructions bool `json:"gpt62_cache_default_instructions"`

	// Plus 代理池仅声明节点、账号分配与可选默认池（默认不启用），不改变账号的
	// 订阅档位或全局代理规则；是否使用池仍由请求的 Plus 资格决定。
	PlusProxyPools         []PlusProxyPool    `json:"plus_proxy_pools"`
	PlusProxyAccounts      []PlusProxyAccount `json:"plus_proxy_accounts"`
	PlusProxyDefaultPoolID string             `json:"plus_proxy_default_pool_id"` // 空 = 不使用默认池；否则未显式分配的账号使用该池
}

// rawConfig 全部为指针字段：nil 表示用户未设置，用于区分"未出现"与"零值"。
type rawConfig struct {
	WebSocketEnabled                 *bool             `json:"websocket_enabled"`
	HTTPFallbackBeforeFirstEvent     *bool             `json:"http_fallback_before_first_event"`
	DialTimeoutSeconds               *int              `json:"dial_timeout_seconds"`
	FirstEventTimeoutSeconds         *int              `json:"first_event_timeout_seconds"`
	EventReadTimeoutSeconds          *int              `json:"event_read_timeout_seconds"`
	IdleWebSocketTimeoutSeconds      *int              `json:"idle_websocket_timeout_seconds"`
	MaxIdleWebSocketsPerAccount      *int              `json:"max_idle_websockets_per_account"`
	MaxWebSocketMessageBytes         *int64            `json:"max_websocket_message_bytes"`
	MaxRequestBodyBytes              *int64            `json:"max_request_body_bytes"`
	MaxCachedTransports              *int              `json:"max_cached_transports"`
	MaxIdleConnections               *int              `json:"max_idle_connections"`
	MaxIdleConnectionsPerHost        *int              `json:"max_idle_connections_per_host"`
	MaxConnectionsPerHost            *int              `json:"max_connections_per_host"`
	IdleHTTPConnectionTimeoutSeconds *int              `json:"idle_http_connection_timeout_seconds"`
	TLSHandshakeTimeoutSeconds       *int              `json:"tls_handshake_timeout_seconds"`
	TCPKeepAliveSeconds              *int              `json:"tcp_keep_alive_seconds"`
	EnableHTTP2                      *bool             `json:"enable_http2"`
	ProxyMode                        *string           `json:"proxy_mode"`
	FixedProxyURL                    *string           `json:"fixed_proxy_url"`
	ExtraHeaders                     map[string]string `json:"extra_headers"`
	WebSocketScope                   *string           `json:"websocket_scope"`
	WebSocketAccounts                []int64           `json:"websocket_accounts"`
	RequestTimezoneMode              *string           `json:"request_timezone_mode"`
	FixedRequestTimezone             *string           `json:"fixed_request_timezone"`
	RequestTimezoneProbeURLs         []string          `json:"request_timezone_probe_urls"`
	GPT62CacheDefaultInstructions    *bool             `json:"gpt62_cache_default_instructions"`

	PlusProxyPools         []PlusProxyPool    `json:"plus_proxy_pools"`
	PlusProxyAccounts      []PlusProxyAccount `json:"plus_proxy_accounts"`
	PlusProxyDefaultPoolID *string            `json:"plus_proxy_default_pool_id"`
}

// Default 返回默认配置。
// 二进制中无独立函数体（被完全内联进 Parse），默认值来自 rodata 模板 @0x100af2a38。
// v0.3.2 偏离原版：event_read_timeout_seconds 由 300 提到 900——参考实现
// （sub2api-bps 原生 WS 转发器）的读超时默认为 15 分钟；长思考/长工具执行
// 的静默期超过 5 分钟会被原版直接掐断，客户端表现为 upstream_stream_read_error。
// v0.3.8 偏离原版：dial_timeout_seconds 10→30、idle_websocket_timeout_seconds
// 90→900、max_idle_websockets_per_account 2→4，取多任务交错续聊场景的建议值
// （docs/WS连接池配置笔记.md）。ui/index.html 表单默认值须与此一致。
func Default() Config {
	return Config{
		WebSocketEnabled:                 true,
		HTTPFallbackBeforeFirstEvent:     true,
		DialTimeoutSeconds:               30,
		FirstEventTimeoutSeconds:         30,
		EventReadTimeoutSeconds:          900,
		IdleWebSocketTimeoutSeconds:      900,
		MaxIdleWebSocketsPerAccount:      4,
		MaxWebSocketMessageBytes:         16 << 20,  // 16 MiB（e2e 对照原版二进制确认；此前与分析文档一起抄反）
		MaxRequestBodyBytes:              256 << 20, // 256 MiB
		MaxCachedTransports:              5000,
		MaxIdleConnections:               240,
		MaxIdleConnectionsPerHost:        120,
		MaxConnectionsPerHost:            240,
		IdleHTTPConnectionTimeoutSeconds: 90,
		TLSHandshakeTimeoutSeconds:       10,
		TCPKeepAliveSeconds:              30,
		EnableHTTP2:                      true,
		ProxyMode:                        "account",
		FixedProxyURL:                    "",
		ExtraHeaders:                     map[string]string{},
		WebSocketScope:                   "all",
		WebSocketAccounts:                []int64{},
		RequestTimezoneMode:              "egress_auto",
		FixedRequestTimezone:             "",
		RequestTimezoneProbeURLs:         []string{},
		GPT62CacheDefaultInstructions:    false,
		PlusProxyPools:                   []PlusProxyPool{},
		PlusProxyAccounts:                []PlusProxyAccount{},
		PlusProxyDefaultPoolID:           "",
	}
}

// Parse 解析配置 JSON，返回配置与其规范化序列化。
//
// 行为（@0x100512aa0）：
//   - 空输入（TrimSpace 后为空）视为 "{}"，即全默认值；
//   - DisallowUnknownFields：未知字段报错；
//   - 二次 Decode 保证输入恰好是一个 JSON 对象（无尾随内容）；
//   - 校验失败返回零值 Config。
func Parse(data []byte) (Config, []byte, error) {
	var raw rawConfig
	cfg := Default()
	trimmed := bytes.TrimSpace(data)
	if len(trimmed) == 0 {
		trimmed = []byte("{}")
	}
	dec := json.NewDecoder(bytes.NewReader(trimmed))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&raw); err != nil {
		return Config{}, nil, fmt.Errorf("解析配置: %w", err)
	}
	var extra any
	if err := dec.Decode(&extra); err == nil {
		return Config{}, nil, errors.New("配置只能包含一个 JSON 对象")
	} else if !errors.Is(err, io.EOF) {
		return Config{}, nil, fmt.Errorf("配置末尾存在无效内容: %w", err)
	}
	applyRaw(&cfg, &raw)
	if err := cfg.Validate(); err != nil {
		return Config{}, nil, err
	}
	if err := cfg.normalizePlusProxyPools(); err != nil {
		return Config{}, nil, err
	}
	normalized, err := json.Marshal(cfg)
	return cfg, normalized, err
}

// applyRaw 仅覆盖用户显式设置的字段（nil 跳过）。
func applyRaw(cfg *Config, raw *rawConfig) {
	if raw.WebSocketEnabled != nil {
		cfg.WebSocketEnabled = *raw.WebSocketEnabled
	}
	if raw.HTTPFallbackBeforeFirstEvent != nil {
		cfg.HTTPFallbackBeforeFirstEvent = *raw.HTTPFallbackBeforeFirstEvent
	}
	if raw.DialTimeoutSeconds != nil {
		cfg.DialTimeoutSeconds = *raw.DialTimeoutSeconds
	}
	if raw.FirstEventTimeoutSeconds != nil {
		cfg.FirstEventTimeoutSeconds = *raw.FirstEventTimeoutSeconds
	}
	if raw.EventReadTimeoutSeconds != nil {
		cfg.EventReadTimeoutSeconds = *raw.EventReadTimeoutSeconds
	}
	if raw.IdleWebSocketTimeoutSeconds != nil {
		cfg.IdleWebSocketTimeoutSeconds = *raw.IdleWebSocketTimeoutSeconds
	}
	if raw.MaxIdleWebSocketsPerAccount != nil {
		cfg.MaxIdleWebSocketsPerAccount = *raw.MaxIdleWebSocketsPerAccount
	}
	if raw.MaxWebSocketMessageBytes != nil {
		cfg.MaxWebSocketMessageBytes = *raw.MaxWebSocketMessageBytes
	}
	if raw.MaxRequestBodyBytes != nil {
		cfg.MaxRequestBodyBytes = *raw.MaxRequestBodyBytes
	}
	if raw.MaxCachedTransports != nil {
		cfg.MaxCachedTransports = *raw.MaxCachedTransports
	}
	if raw.MaxIdleConnections != nil {
		cfg.MaxIdleConnections = *raw.MaxIdleConnections
	}
	if raw.MaxIdleConnectionsPerHost != nil {
		cfg.MaxIdleConnectionsPerHost = *raw.MaxIdleConnectionsPerHost
	}
	if raw.MaxConnectionsPerHost != nil {
		cfg.MaxConnectionsPerHost = *raw.MaxConnectionsPerHost
	}
	if raw.IdleHTTPConnectionTimeoutSeconds != nil {
		cfg.IdleHTTPConnectionTimeoutSeconds = *raw.IdleHTTPConnectionTimeoutSeconds
	}
	if raw.TLSHandshakeTimeoutSeconds != nil {
		cfg.TLSHandshakeTimeoutSeconds = *raw.TLSHandshakeTimeoutSeconds
	}
	if raw.TCPKeepAliveSeconds != nil {
		cfg.TCPKeepAliveSeconds = *raw.TCPKeepAliveSeconds
	}
	if raw.EnableHTTP2 != nil {
		cfg.EnableHTTP2 = *raw.EnableHTTP2
	}
	if raw.ProxyMode != nil {
		cfg.ProxyMode = strings.ToLower(strings.TrimSpace(*raw.ProxyMode))
	}
	if raw.FixedProxyURL != nil {
		cfg.FixedProxyURL = strings.TrimSpace(*raw.FixedProxyURL)
	}
	if raw.ExtraHeaders != nil {
		cfg.ExtraHeaders = cloneHeaders(raw.ExtraHeaders)
	}
	if raw.WebSocketScope != nil {
		cfg.WebSocketScope = strings.ToLower(strings.TrimSpace(*raw.WebSocketScope))
	}
	if raw.WebSocketAccounts != nil {
		cfg.WebSocketAccounts = append([]int64(nil), raw.WebSocketAccounts...)
	}
	if raw.RequestTimezoneMode != nil {
		cfg.RequestTimezoneMode = strings.ToLower(strings.TrimSpace(*raw.RequestTimezoneMode))
	}
	if raw.FixedRequestTimezone != nil {
		cfg.FixedRequestTimezone = strings.TrimSpace(*raw.FixedRequestTimezone)
	}
	if raw.RequestTimezoneProbeURLs != nil {
		cleaned := make([]string, 0, len(raw.RequestTimezoneProbeURLs))
		for _, rawURL := range raw.RequestTimezoneProbeURLs {
			cleaned = append(cleaned, strings.TrimSpace(rawURL))
		}
		cfg.RequestTimezoneProbeURLs = cleaned
	}
	if raw.GPT62CacheDefaultInstructions != nil {
		cfg.GPT62CacheDefaultInstructions = *raw.GPT62CacheDefaultInstructions
	}
	if raw.PlusProxyPools != nil {
		cfg.PlusProxyPools = clonePlusProxyPools(raw.PlusProxyPools)
	}
	if raw.PlusProxyAccounts != nil {
		cfg.PlusProxyAccounts = append([]PlusProxyAccount{}, raw.PlusProxyAccounts...)
		for i := range cfg.PlusProxyAccounts {
			cfg.PlusProxyAccounts[i].PoolID = strings.TrimSpace(cfg.PlusProxyAccounts[i].PoolID)
		}
	}
	if raw.PlusProxyDefaultPoolID != nil {
		cfg.PlusProxyDefaultPoolID = strings.TrimSpace(*raw.PlusProxyDefaultPoolID)
	}
}

// Validate 校验配置（@0x100513200，错误文案逐字节对齐二进制）。
func (c Config) Validate() error {
	timeouts := map[string]int{
		"dial_timeout_seconds":                 c.DialTimeoutSeconds,
		"first_event_timeout_seconds":          c.FirstEventTimeoutSeconds,
		"event_read_timeout_seconds":           c.EventReadTimeoutSeconds,
		"idle_websocket_timeout_seconds":       c.IdleWebSocketTimeoutSeconds,
		"idle_http_connection_timeout_seconds": c.IdleHTTPConnectionTimeoutSeconds,
		"tls_handshake_timeout_seconds":        c.TLSHandshakeTimeoutSeconds,
		"tcp_keep_alive_seconds":               c.TCPKeepAliveSeconds,
	}
	for name, v := range timeouts {
		if v < 0 || v > 3600 {
			return fmt.Errorf("%s 必须在 0 到 3600 之间", name)
		}
	}
	if c.DialTimeoutSeconds == 0 || c.FirstEventTimeoutSeconds == 0 {
		return errors.New("dial_timeout_seconds 和 first_event_timeout_seconds 必须大于 0")
	}
	if c.MaxIdleWebSocketsPerAccount < 0 || c.MaxIdleWebSocketsPerAccount > 128 {
		return errors.New("max_idle_websockets_per_account 必须在 0 到 128 之间")
	}
	limits := map[string]int{
		"max_cached_transports":         c.MaxCachedTransports,
		"max_idle_connections":          c.MaxIdleConnections,
		"max_idle_connections_per_host": c.MaxIdleConnectionsPerHost,
		"max_connections_per_host":      c.MaxConnectionsPerHost,
	}
	for name, v := range limits {
		if v < 1 || v > 100000 {
			return fmt.Errorf("%s 必须在 1 到 100000 之间", name)
		}
	}
	if c.MaxWebSocketMessageBytes < 1<<20 || c.MaxWebSocketMessageBytes > 1<<30 {
		return errors.New("max_websocket_message_bytes 必须在 1 MiB 到 1 GiB 之间")
	}
	if c.MaxRequestBodyBytes < 1<<20 || c.MaxRequestBodyBytes > 1<<30 {
		return errors.New("max_request_body_bytes 必须在 1 MiB 到 1 GiB 之间")
	}
	switch c.ProxyMode {
	case "account", "disabled", "fixed":
	default:
		return errors.New("proxy_mode 只能是 account、disabled 或 fixed")
	}
	switch c.WebSocketScope {
	case "all", "allowlist", "denylist":
	default:
		return errors.New("websocket_scope 只能是 all、allowlist 或 denylist")
	}
	if c.WebSocketScope == "all" && len(c.WebSocketAccounts) > 0 {
		return errors.New("websocket_scope=all 时不允许设置 websocket_accounts")
	}
	if len(c.WebSocketAccounts) > 1024 {
		return errors.New("websocket_accounts 最多 1024 个账号")
	}
	seen := make(map[int64]struct{}, len(c.WebSocketAccounts))
	for _, id := range c.WebSocketAccounts {
		if id <= 0 {
			return errors.New("websocket_accounts 中的账号 ID 必须为正整数")
		}
		if _, dup := seen[id]; dup {
			return errors.New("websocket_accounts 中的账号 ID 重复")
		}
		seen[id] = struct{}{}
	}
	if c.ProxyMode == "fixed" {
		if _, err := ParseProxyURL(c.FixedProxyURL); err != nil {
			return fmt.Errorf("fixed_proxy_url: %w", err)
		}
	} else if c.FixedProxyURL != "" {
		return errors.New("仅 proxy_mode=fixed 时允许设置 fixed_proxy_url")
	}
	for k, v := range c.ExtraHeaders {
		canonical := textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))
		if canonical == "" || protectedHeader(canonical) {
			return fmt.Errorf("extra_headers 不允许设置 %q", k)
		}
		if strings.IndexAny(v, "\r\n") >= 0 || len(v) > 8192 {
			return fmt.Errorf("extra_headers[%s] 的值无效", canonical)
		}
	}
	switch c.RequestTimezoneMode {
	case "off", "egress_auto", "fixed":
	default:
		return errors.New("request_timezone_mode 只能是 off、egress_auto 或 fixed")
	}
	if c.RequestTimezoneMode == "fixed" {
		if !timezone.IsAllowed(c.FixedRequestTimezone) {
			return errors.New("request_timezone_mode=fixed 时 fixed_request_timezone 必须是合法的 IANA 时区")
		}
	} else if c.FixedRequestTimezone != "" {
		return errors.New("仅 request_timezone_mode=fixed 时允许设置 fixed_request_timezone")
	}
	if len(c.RequestTimezoneProbeURLs) > 8 {
		return errors.New("request_timezone_probe_urls 最多 8 个地址")
	}
	for _, rawURL := range c.RequestTimezoneProbeURLs {
		if err := validateProbeURL(rawURL); err != nil {
			return fmt.Errorf("request_timezone_probe_urls: %w", err)
		}
	}
	return c.validatePlusProxy()
}

func validateProbeURL(raw string) error {
	if raw == "" {
		return errors.New("探测地址不能为空")
	}
	u, err := url.Parse(raw)
	if err != nil || u.Host == "" {
		return fmt.Errorf("探测地址无效 %q", raw)
	}
	if host, _ := splitHostPort(u.Host); host == "" {
		return fmt.Errorf("探测地址无效 %q", raw)
	}
	switch strings.ToLower(u.Scheme) {
	case "http", "https":
		return nil
	default:
		return fmt.Errorf("探测地址仅支持 http 或 https 协议: %q", raw)
	}
}

// WSAccountAllowed 判断账号是否允许使用 WS 传输（v0.3.0 扩展）。
// scope=all 时全部允许；allowlist 时仅名单内账号允许（空名单 = 无人）；
// denylist（v0.3.8）时名单内账号排除、其余允许（空名单 = 全部）。
// "全部/名单"都只在 OpenAI OAuth 账号范围内有意义——非该类型的请求
// 在 Forward 入口即被拒绝（PLUGIN_SCOPE_MISMATCH），不会走到这里。
func (c Config) WSAccountAllowed(accountID int64) bool {
	switch c.WebSocketScope {
	case "allowlist":
		return slices.Contains(c.WebSocketAccounts, accountID)
	case "denylist":
		return !slices.Contains(c.WebSocketAccounts, accountID)
	}
	return true
}

// ResolveProxy 按代理模式解析出站代理。
//
// 返回值：u 为解析后的代理 URL（含凭据，可为 nil）；sanitized 为脱敏
// （去掉 User 信息）后的 URL 字符串，用作连接池分桶 key；无代理时
// sanitized 为哨兵值 "direct"。
func (c Config) ResolveProxy(accountProxyURL string) (*url.URL, string, error) {
	var candidate string
	switch c.ProxyMode {
	case "fixed":
		candidate = c.FixedProxyURL
	case "account":
		candidate = strings.TrimSpace(accountProxyURL)
	default: // "disabled"
		candidate = ""
	}
	if candidate == "" {
		return nil, "direct", nil
	}
	u, err := ParseProxyURL(candidate)
	if err != nil {
		return nil, "", err
	}
	sanitized := *u
	sanitized.User = nil
	return u, sanitized.String(), nil
}

// ParseProxyURL 解析并校验代理地址（@0x100513cc0）。
func ParseProxyURL(raw string) (*url.URL, error) {
	u, err := url.Parse(strings.TrimSpace(raw))
	if err != nil {
		return nil, errors.New("代理地址无效")
	}
	if host, _ := splitHostPort(u.Host); host == "" {
		return nil, errors.New("代理地址无效")
	}
	switch strings.ToLower(u.Scheme) {
	case "http", "https", "socks5", "socks5h":
	default:
		return nil, errors.New("代理协议仅支持 http、https、socks5 或 socks5h")
	}
	return u, nil
}

// splitHostPort 对应 net/url 的内部函数（二进制直接调用了
// net/url.splitHostPort @0x1002bef50）。这里实现等价逻辑。
func splitHostPort(hostPort string) (host, port string) {
	colon := strings.LastIndexByte(hostPort, ':')
	if colon == -1 {
		return hostPort, ""
	}
	if i := strings.IndexByte(hostPort, ']'); i > -1 && i < colon {
		return strings.Trim(hostPort[:colon], "[]"), hostPort[colon+1:]
	}
	return hostPort[:colon], hostPort[colon+1:]
}

// protectedHeader 判断该头是否禁止通过 extra_headers 覆盖（@0x513e70）。
// 输入应为 Canonical MIME 形式。受保护头包括 WebSocket/HTTP 协议关键头、
// 鉴权头，以及 OpenAI 会话身份头 Openai-Beta。
func protectedHeader(canonicalKey string) bool {
	switch canonicalKey {
	case "Te", "Host", "Cookie", "Trailer", "Upgrade", "Connection",
		"Openai-Beta", "Authorization", "Content-Length", "Transfer-Encoding",
		"Proxy-Authorization":
		return true
	}
	return strings.HasPrefix(strings.ToLower(canonicalKey), "sec-websocket-")
}

// cloneHeaders 克隆附加头 map，键做 TrimSpace + Canonical 规范化（@0x514190）。
func cloneHeaders(src map[string]string) map[string]string {
	out := make(map[string]string, len(src))
	if src == nil {
		return out
	}
	for k, v := range src {
		out[textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))] = v
	}
	return out
}
