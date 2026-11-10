# pluginconfig 包逆向分析

> 逆向对象：`openai-ws-sse-accelerator.s2plugin` (v0.2.2) darwin-arm64 二进制
> 函数区间：`0x100512aa0 - 0x100514430`（见 `disasm/pluginconfig.annot.s`）
> 置信度：**高** —— Config 结构体字段/偏移/json tag 直接从 Go 反射类型元数据解析得出（0x100c6b758），非推测。

## 1. Config 结构体（精确还原）

来源：Go 类型描述符 `0x100c6b758`（Parse 末尾 `json.Marshal` 的目标类型），size=0xa8，20 个字段。
字段表原始数据位于 `0x100c6b7b8`，每个 `StructField` 24 字节（nameRel(4)+pad(4)+typ(8)+offset(8)），name 偏移相对模块基址 0x100000000。

```go
type Config struct {                                    // 偏移    默认值(模板@0x100af2a38)
    WebSocketEnabled               bool    `json:"websocket_enabled"`                 // +0x00   true
    HTTPFallbackBeforeFirstEvent   bool    `json:"http_fallback_before_first_event"`  // +0x01   true
    DialTimeoutSeconds             int     `json:"dial_timeout_seconds"`              // +0x08   10
    FirstEventTimeoutSeconds       int     `json:"first_event_timeout_seconds"`       // +0x10   30
    EventReadTimeoutSeconds        int     `json:"event_read_timeout_seconds"`        // +0x18   300
    IdleWebSocketTimeoutSeconds    int     `json:"idle_websocket_timeout_seconds"`    // +0x20   90
    MaxIdleWebSocketsPerAccount    int     `json:"max_idle_websockets_per_account"`   // +0x28   2
    MaxWebSocketMessageBytes       int64   `json:"max_websocket_message_bytes"`       // +0x30   256<<20
    MaxRequestBodyBytes            int64   `json:"max_request_body_bytes"`            // +0x38   16<<20
    MaxCachedTransports            int     `json:"max_cached_transports"`             // +0x40   5000
    MaxIdleConnections             int     `json:"max_idle_connections"`              // +0x48   240
    MaxIdleConnectionsPerHost      int     `json:"max_idle_connections_per_host"`     // +0x50   120
    MaxConnectionsPerHost          int     `json:"max_connections_per_host"`          // +0x58   240
    IdleHTTPConnectionTimeoutSeconds int   `json:"idle_http_connection_timeout_seconds"` // +0x60 90
    TLSHandshakeTimeoutSeconds     int     `json:"tls_handshake_timeout_seconds"`     // +0x68   10
    TCPKeepAliveSeconds            int     `json:"tcp_keep_alive_seconds"`            // +0x70   30
    EnableHTTP2                    bool    `json:"enable_http2"`                      // +0x78   true
    ProxyMode                      string  `json:"proxy_mode"`                        // +0x80   "account"
    FixedProxyURL                  string  `json:"fixed_proxy_url"`                   // +0x90   ""
    ExtraHeaders                   map[string]string `json:"extra_headers"`          // +0xa0   空 map
}
```

证据：
- 字段名+tag：name 编码 `\x03<len><Name>\x18json:"..."`，例如 `WebSocketEnabled json:"websocket_enabled"` @0x100bbc730。
- 默认值模板：0xa8 字节 rodata 模板 @ `0x100af2a38`（Parse 内联 Default() 时整体拷贝，见 0x100512afc-0x100512b34 的 ldp/stp q16 序列）。+0x80 处为指向 `"account"`（@0x10058927e, len 7）的字符串头。
- Default() 无独立函数体（被完全内联进 Parse；`pluginconfig.Default` 名字只出现在内联表）。

## 2. rawConfig（JSON 解码中间结构）

全部为指针字段（判别"用户是否设置"），总大小同为 0xa8。布局按 applyRaw 的读写顺序还原（applyRaw @0x100513000）：

```go
type rawConfig struct {                                  // 偏移
    WebSocketEnabled             *bool     `json:"websocket_enabled"`                // +0x00
    HTTPFallbackBeforeFirstEvent *bool     `json:"http_fallback_before_first_event"` // +0x08
    DialTimeoutSeconds           *int      `json:"dial_timeout_seconds"`             // +0x10
    FirstEventTimeoutSeconds     *int      `json:"first_event_timeout_seconds"`      // +0x18
    EventReadTimeoutSeconds      *int      `json:"event_read_timeout_seconds"`       // +0x20
    IdleWebSocketTimeoutSeconds  *int      `json:"idle_websocket_timeout_seconds"`   // +0x28
    MaxIdleWebSocketsPerAccount  *int      `json:"max_idle_websockets_per_account"`  // +0x30
    MaxWebSocketMessageBytes     *int64    `json:"max_websocket_message_bytes"`      // +0x38
    MaxRequestBodyBytes          *int64    `json:"max_request_body_bytes"`           // +0x40
    MaxCachedTransports          *int      `json:"max_cached_transports"`            // +0x48
    MaxIdleConnections           *int      `json:"max_idle_connections"`             // +0x50
    MaxIdleConnectionsPerHost    *int      `json:"max_idle_connections_per_host"`    // +0x58
    MaxConnectionsPerHost        *int      `json:"max_connections_per_host"`         // +0x60
    IdleHTTPConnectionTimeoutSeconds *int  `json:"idle_http_connection_timeout_seconds"` // +0x68
    TLSHandshakeTimeoutSeconds   *int      `json:"tls_handshake_timeout_seconds"`    // +0x70
    TCPKeepAliveSeconds          *int      `json:"tcp_keep_alive_seconds"`           // +0x78
    EnableHTTP2                  *bool     `json:"enable_http2"`                     // +0x80
    ProxyMode                    *string   `json:"proxy_mode"`                       // +0x88
    FixedProxyURL                *string   `json:"fixed_proxy_url"`                  // +0x98
    ExtraHeaders                 map[string]string `json:"extra_headers"`            // +0xa0
}
```

（rawConfig 的精确字段顺序以 Config 对齐为准：applyRaw 中 raw+0x10→cfg+0x08、raw+0x18→cfg+0x10 … raw+0x78→cfg+0x70、raw+0x80→cfg+0x78 逐槽位对应，仅去掉了 bool 打包。）

## 3. Parse（@0x100512aa0）

签名（三返回值：栈上 Config + 寄存器 []byte + error）：

```go
func Parse(data []byte) (cfg Config, normalized []byte, err error) {
    var raw rawConfig
    cfg = Default()                                  // 模板拷贝 + makemap_small 建空 ExtraHeaders
    trimmed := bytes.TrimSpace(data)                 // 0x100512b84
    if len(trimmed) == 0 {
        trimmed = []byte("{}")                       // 内联 "{}" @0x100512bb0 (strh 0x7d7b)
    }
    dec := json.NewDecoder(bytes.NewReader(trimmed)) // 0x100512c34
    dec.DisallowUnknownFields()                      // 0x100512c3c —— 未知字段报错
    if err := dec.Decode(&raw); err != nil {
        return Config{}, nil, fmt.Errorf("解析配置: %w", err)        // fmt@0x10058fe96
    }
    var extra any
    if err := dec.Decode(&extra); err == nil {
        return Config{}, nil, errors.New("配置只能包含一个 JSON 对象") // @0x1005a0a0a (36B)
    } else if err != io.EOF {                        // ifaceeq @0x100512d48
        return Config{}, nil, fmt.Errorf("配置末尾存在无效内容: %w", err) // @0x10059f122 (34B)
    }
    applyRaw(&cfg, &raw)
    if err := cfg.Validate(); err != nil {
        return Config{}, nil, err
    }
    normalized, err := json.Marshal(cfg)             // encoding/json/v2.Marshal @0x100512f94
    return cfg, normalized, err                      // Marshal 错误原样透传（实际不可能失败）
}
```

细节证据：
- 空输入→`"{}"`：0x100512b88 `cbz x1`（TrimSpace 后长度 0）→ strh #0x7d7b（"{}"）。
- 双重 Decode 检查"恰好一个 JSON 对象"：第二次 Decode 目标为 `any`（x1=*any rtype @0x100b47000+0xe78）；err==nil → "只能包含一个对象"；err!=io.EOF → "末尾无效内容"。
- 返回的 normalized JSON 与 UI 的 `result.config || result.normalized_config` 呼应。

## 4. applyRaw（@0x100513000）

`func applyRaw(cfg *Config, raw *rawConfig)` —— 仅覆盖用户显式设置的字段（nil 跳过）：

```go
func applyRaw(cfg *Config, raw *rawConfig) {
    if raw.WebSocketEnabled != nil { cfg.WebSocketEnabled = *raw.WebSocketEnabled }
    if raw.HTTPFallbackBeforeFirstEvent != nil { cfg.HTTPFallbackBeforeFirstEvent = *raw.HTTPFallbackBeforeFirstEvent }
    // 14 个数值字段同型：if raw.X != nil { cfg.X = *raw.X }
    //   （DialTimeout…TCPKeepAlive，含两个 int64）
    if raw.EnableHTTP2 != nil { cfg.EnableHTTP2 = *raw.EnableHTTP2 }
    if raw.ProxyMode != nil {
        cfg.ProxyMode = strings.ToLower(strings.TrimSpace(*raw.ProxyMode))  // 0x100513138
    }
    if raw.FixedProxyURL != nil {
        cfg.FixedProxyURL = strings.TrimSpace(*raw.FixedProxyURL)           // 0x100513174
    }
    if raw.ExtraHeaders != nil {
        cfg.ExtraHeaders = cloneHeaders(raw.ExtraHeaders)                   // 0x1005131ac
    }
}
```

## 5. Config.Validate（@0x100513200，值接收者）

按执行顺序（错误消息均为常量字符串，errors.New）：

```go
func (c Config) Validate() error {
    // (1) 七个秒级字段 ∈ [0,3600]（map 遍历，key 为字段名）
    timeouts := map[string]int{                       // mapassign×7 @0x10051328c-0x100513394
        "dial_timeout_seconds":                 c.DialTimeoutSeconds,
        "first_event_timeout_seconds":          c.FirstEventTimeoutSeconds,
        "event_read_timeout_seconds":           c.EventReadTimeoutSeconds,
        "idle_websocket_timeout_seconds":       c.IdleWebSocketTimeoutSeconds,
        "idle_http_connection_timeout_seconds": c.IdleHTTPConnectionTimeoutSeconds,
        "tls_handshake_timeout_seconds":        c.TLSHandshakeTimeoutSeconds,
        "tcp_keep_alive_seconds":               c.TCPKeepAliveSeconds,
    }
    for name, v := range timeouts {
        if !(0 <= v && v <= 3600) {                   // cmp #0xe10 无符号比较 @0x1005133ec
            return fmt.Errorf("%s 必须在 0 到 3600 之间", name)   // @0x10059b319
        }
    }
    // (2) 必填下限
    if c.DialTimeoutSeconds == 0 || c.FirstEventTimeoutSeconds == 0 {   // @0x100513468
        return errors.New("dial_timeout_seconds 和 first_event_timeout_seconds 必须大于 0") // @0x1005b27db (67B)
    }
    // (3)
    if uint(c.MaxIdleWebSocketsPerAccount) > 128 {    // cmp #0x80 @0x10051347c
        return errors.New("max_idle_websockets_per_account 必须在 0 到 128 之间") // @0x1005af32c (58B)
    }
    // (4) 四个连接数上限 ∈ [1,100000]
    limits := map[string]int{                         // @0x1005134d0-0x100513574
        "max_cached_transports":          c.MaxCachedTransports,
        "max_idle_connections":           c.MaxIdleConnections,
        "max_idle_connections_per_host":  c.MaxIdleConnectionsPerHost,
        "max_connections_per_host":       c.MaxConnectionsPerHost,
    }
    for name, v := range limits {
        if !(1 <= v && v <= 100000) {                 // sub #1; cmp #0x1869f @0x100513644
            return fmt.Errorf("%s 必须在 1 到 100000 之间", name)  // @0x10059cf94 (32B)
        }
    }
    // (5) 消息/请求体上限 ∈ [1MiB, 1GiB]
    if !(1<<20 <= c.MaxWebSocketMessageBytes && c.MaxWebSocketMessageBytes <= 1<<30) { // @0x1005136cc
        return errors.New("max_websocket_message_bytes 必须在 1 MiB 到 1 GiB 之间")    // @0x1005b007f (60B)
    }
    if !(1<<20 <= c.MaxRequestBodyBytes && c.MaxRequestBodyBytes <= 1<<30) {          // @0x1005136e4
        return errors.New("max_request_body_bytes 必须在 1 MiB 到 1 GiB 之间")        // @0x1005adc69 (55B)
    }
    // (6) 代理模式（内联逐字节比较 "account"/"disabled"/"fixed"）
    switch c.ProxyMode {
    case "account", "disabled", "fixed":
    default:
        return errors.New("proxy_mode 只能是 account、disabled 或 fixed")  // @0x1005aa6ca (49B)
    }
    // (7) fixed 地址解析 / 非 fixed 禁止设置
    if c.ProxyMode == "fixed" {
        if _, _, err := ...ParseProxyURL(c.FixedProxyURL); err != nil {  // @0x1005137e8
            return fmt.Errorf("fixed_proxy_url: %w", err)                // @0x100592336 (19B)
        }
    } else if c.FixedProxyURL != "" {                                    // @0x100513868
        return errors.New("仅 proxy_mode=fixed 时允许设置 fixed_proxy_url") // @0x1005ac1ff (52B)
    }
    // (8) 附加请求头检查（仅当 ExtraHeaders != nil）
    for k, v := range c.ExtraHeaders {
        canonical := textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))  // @0x1005139d4
        if canonical == "" || protectedHeader(canonical) {                   // @0x100513a00
            return fmt.Errorf("extra_headers 不允许设置 %q", k)             // @0x10059cfb4 (32B)，原 key
        }
        if strings.IndexAny(v, "\r\n") >= 0 || len(v) > 8192 {               // @0x100513a18，0x2000=8192
            return fmt.Errorf("extra_headers[%s] 的值无效", canonical)       // @0x10059b337 (30B)，规范 key
        }
    }
    return nil
}
```

注意 (1) 的顺序证据：mapassign #5 value=[sp+0x378]=cfg+0x60 (IdleHTTP) 搭配 36 字符键 `idle_http_connection_timeout_seconds`（@0x1005a0a2e）；#6 value=cfg+0x68 (TLSHandshake) 搭配 29 字符键；#7 value=cfg+0x70 (TCPKeepAlive) 搭配 22 字符键 —— 与类型元数据一致。

## 6. Config.ResolveProxy（@0x100513b60，值接收者；指针包装器 @0x1005142a0）

```go
func (c Config) ResolveProxy(accountProxyURL string) (*url.URL, string, error) {
    var candidate string
    switch c.ProxyMode {                       // 内联比较 @0x100513b84-0x100513be8
    case "fixed":
        candidate = c.FixedProxyURL
    case "account":
        candidate = strings.TrimSpace(accountProxyURL)
    default: // "disabled"
        candidate = ""
    }
    if candidate == "" {
        return nil, "direct", nil              // 常量 "direct" @0x100588256
    }
    u, err := ParseProxyURL(candidate)
    if err != nil {
        return nil, "", err
    }
    sanitized := *u
    sanitized.User = nil                       // 拷贝 0x90B URL 后清 +0x20 (User) @0x100513c55
    return u, sanitized.String(), nil          // 返回原始 u（含凭据）+ 脱敏串（连接池 key）
}
```

## 7. ParseProxyURL（@0x100513cc0）

```go
func ParseProxyURL(raw string) (*url.URL, error) {
    u, err := url.Parse(strings.TrimSpace(raw))
    if err != nil {
        return nil, errors.New("代理地址无效")          // @0x1005917bc (18B)
    }
    if host, _ := splitHostPort(u.Host); host == "" {  // net/url.splitHostPort @0x1002bef50
        return nil, errors.New("代理地址无效")
    }
    switch strings.ToLower(u.Scheme) {                 // @0x100513d40
    case "http", "https", "socks5", "socks5h":         // 内联 4/5/6/7 字节比较
    default:
        return nil, errors.New("代理协议仅支持 http、https、socks5 或 socks5h") // @0x1005adca0 (55B)
    }
    return u, nil
}
```

（错误路径 @0x100513cf8 与 scheme 路径 @0x100513e18 都用 errors.New 常量串，无 %w 包装。）

## 8. protectedHeader（@0x100513e70）

`func protectedHeader(canonicalKey string) bool`。入口先 `CanonicalMIMEHeaderKey`（幂等），随后按长度跳转表（@0x100af1000+0xca0，len-2 索引 0..17）做内联逐字节比较。受保护清单（全部命中 → true）：

| 长度 | 头 | 证据地址 |
|---|---|---|
| 2 | `Te` | 0x100513eb0 |
| 4 | `Host` | 0x100513ec4 |
| 6 | `Cookie` | 0x100513edc |
| 7 | `Trailer`、`Upgrade` | 0x100513f04 / 0x100513f34 |
| 10 | `Connection` | 0x100513f64 |
| 11 | `Openai-Beta` | 0x100513f94 |
| 12 | `Authorization` | 0x100513fd0 |
| 13 | `Content-Length` | 0x100514010 |
| 17 | `Transfer-Encoding` | 0x100514054 |
| 19 | `Proxy-Authorization` | 0x1005140a8 |
| ≥14 前缀 | 小写 `sec-websocket-*`（重叠窗口比较 "sec-webs"[0:8] ∧ "bsocket-"[6:14]） | 0x100514110 |

## 9. cloneHeaders（@0x100514190）

```go
func cloneHeaders(src map[string]string) map[string]string {
    out := make(map[string]string)             // 始终非 nil（makemap @0x1005141cc）
    if src == nil { return out }
    for k, v := range src {
        out[textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))] = v  // 值原样
    }
    return out
}
```

## 10. 配置 JSON Schema（对外契约）

```jsonc
{
  "websocket_enabled": bool,                    // 默认 true
  "http_fallback_before_first_event": bool,     // 默认 true
  "dial_timeout_seconds": int,                  // 1..3600，默认 10
  "first_event_timeout_seconds": int,           // 1..3600，默认 30
  "event_read_timeout_seconds": int,            // 0..3600，默认 300（0=不限）
  "idle_websocket_timeout_seconds": int,        // 0..3600，默认 90
  "max_idle_websockets_per_account": int,       // 0..128，默认 2
  "max_websocket_message_bytes": int64,         // 1MiB..1GiB，默认 268435456
  "max_request_body_bytes": int64,              // 1MiB..1GiB，默认 16777216
  "max_cached_transports": int,                 // 1..100000，默认 5000
  "max_idle_connections": int,                  // 1..100000，默认 240
  "max_idle_connections_per_host": int,         // 1..100000，默认 120
  "max_connections_per_host": int,              // 1..100000，默认 240
  "idle_http_connection_timeout_seconds": int,  // 0..3600，默认 90
  "tls_handshake_timeout_seconds": int,         // 0..3600，默认 10
  "tcp_keep_alive_seconds": int,                // 0..3600，默认 30
  "enable_http2": bool,                         // 默认 true
  "proxy_mode": "account"|"disabled"|"fixed",   // 默认 "account"（解析时 ToLower+TrimSpace）
  "fixed_proxy_url": string,                    // 仅 fixed 可设；http/https/socks5/socks5h
  "extra_headers": { "<canonical-header>": string }  // 键自动规范化；值禁 CR/LF 且 ≤8192B
}
```
未知字段 → `DisallowUnknownFields` 报错；空输入视为 `{}`。

## 11. 与其它包的接口

- `transport` 包消费：MaxCachedTransports、MaxIdleConnections*、MaxConnectionsPerHost、IdleHTTPConnectionTimeoutSeconds、TLSHandshakeTimeoutSeconds、TCPKeepAliveSeconds、EnableHTTP2（经 buildTransport @0x100519360）。
- `pluginserver` 消费：WebSocketEnabled、HTTPFallbackBeforeFirstEvent、DialTimeoutSeconds、FirstEventTimeoutSeconds、EventReadTimeoutSeconds、IdleWebSocketTimeoutSeconds、MaxIdleWebSocketsPerAccount、MaxWebSocketMessageBytes、MaxRequestBodyBytes、ExtraHeaders、ResolveProxy。
- 配置 JSON 中 UI 只暴露了 9 个字段，其余 11 个（tls/tcp/http2/连接池上限/extra_headers 等）为隐藏高级项 —— UI html 与本包 schema 的差集即隐藏配置全集。
