# wsbridge 包逆向分析（WebSocket 连接池）

> 分析对象：`openai-ws-sse-accelerator.s2plugin` v0.2.2 darwin-arm64 二进制
> 反汇编存档：`disasm/wsbridge.annot.s`（带 callee 注释）
> 方法：pclntab 恢复函数边界 + llvm-objdump 反汇编 + 字符串常量 dump
> 事实性结论均有地址级证据；推测内容标注 **[推测]**
>
> 当前源码自 v0.3.5 起扩展了原版连接指纹：加入下划线会话头、路由提示及稳定子线程/cache/model 作用域。本文保留 v0.2.2 逆向证据，不代表当前版本完整行为；差异见 [v0.3.5 修复记录](修复记录-v0.3.5-多子代理会话隔离.md)。
>
> v0.3.7 起 `Apply` 不再无条件关闭全部连接（含在用连接），只按配置变化退役受影响的连接；`release` 的关闭改为后台执行。下文 `Apply` 与状态机描述的是原版行为，差异见 [v0.3.7 修复记录](修复记录-v0.3.7-保存配置不中断活跃WS.md)。

## 1. 包职责

`wsbridge` 是上游 WebSocket 连接池：按「连接身份指纹」池化每账号的空闲 WS 连接，
支持会话粘性（conversation → 同一连接复用）、空闲超时清理、按 key 的空闲数量上限、
损坏连接剔除。底层用 `github.com/coder/websocket v1.8.14`。

## 2. 结构体布局（从汇编字段偏移反推）

### Pool（互斥锁在 +0x0，由 CAS 抢锁序列证实）

| 偏移 | 类型 | 证据 |
|---|---|---|
| +0x00 | `mu sync.Mutex` | 0x100525760 CAS 抢锁 / 0x100525a54 unlockSlow |
| +0x08 | `cfg Config`（0xa8=168 字节，内嵌值） | Apply 0x100525934 wbMove 拷贝 168 字节到 +0x8 |
| +0xb0 | `transport *transport.Pool` | Acquire 0x100525b00 `ldr x12,[x0,#0xb0]` 后调 transport.Acquire |
| +0xb8 | `idle map[string][]*conn` | mapaccess1_faststr → slice{ptr,len,cap}（0x100525ce0） |
| +0xc0 | `sticky map[string]*conn` | Acquire 0x100525c0c mapaccess1_faststr → 单指针 |
| +0xc8 | `all map[*conn]struct{}` | mapassign_fast64ptr（0x100526368）/ mapdelete_fast64（removeLocked 0x100526c08） |

### conn（0x48=72 字节，mallocgc(0x48, type@0x100c524a8) @0x100526260）

| 偏移 | 类型 | 证据 |
|---|---|---|
| +0x00 | `ws *websocket.Conn` | Apply close 循环 `ldr x0,[x1]` → closeConn(x0)（0x100526a74） |
| +0x08 | `key string`（connectionKey） | {ptr@+0x8, len@+0x10}，多处 ldp x2,x3,[conn,#8] |
| +0x18 | `account int64` | Acquire 0x1005262a8 存入；stickyKey 第一参数 FormatInt（0x1005279a0） |
| +0x20 | `inUse bool` | 取出时置 1（0x1005262b4/0x100525c94），归还时清 0（0x100526fa0） |
| +0x21 | `removed bool` | removeLocked 幂等门（0x100526bdc）、Apply 批量置位（0x100525a04） |
| +0x28 | `idleSince time.Time`（24B） | release 写 time.Now（0x100526fa4-0x100526fc8）；cleanup 用 time.Sub（0x100526a18）；prune 排序用 Before |
| +0x40 | `stickyKeys map[string]struct{}` | release mapassign（0x1005270e8-0x1005270fc）；removeLocked 反向清理遍历（0x100526d80-0x100526e08） |

### Lease（0x20=32 字节，mallocgc(0x20, type@0x100c25320)）

| 偏移 | 类型 | 证据 |
|---|---|---|
| +0x00 | `pool *Pool` | Release.func1 `ldp x0,x1,[x5]` 取 (pool,conn) |
| +0x08 | `conn *conn` | 同上 |
| +0x10 | `once sync.Once`（16B） | Release/MarkBroken 都走 `sync.(*Once).doSlow`（0x1005275cc / 0x10052763c） |

### Config（wsbridge 本地配置值，0xa8=168 字节，仅还原已知字段）

| 偏移 | 字段 | 证据 |
|---|---|---|
| +0x08 | `dialTimeoutSeconds int64` | Acquire 0x100525d78 读出后 ×1e9 传 context.WithTimeout |
| +0x20 | `idleTimeoutSeconds int64` | cleanup 0x100526924 读 [pool+0x28] ×1e9 比较 |
| +0x28 | `maxIdlePerKey int64` | release 0x100526f34 读 [pool+0x30]；pruneKeyLocked 0x1005271e8 同字段作上限 |
| 其余 | **[推测]** firstEventTimeout / eventReadTimeout / maxMessageBytes 等传输参数 | 168 字节远大于三个字段 |

## 3. 逐函数还原

### connectionKey(rawURL, proxyKey string, account int64, header http.Header) string
`0x100527660-0x100527980`

```go
var connHeaders = [...]string{ // 9 个，栈上表 0x1005276c8-0x100527750
    "Authorization",           // 0x10058dd92 len13
    "Chatgpt-Account-Id",      // 0x1005917ce len18
    "Session-Id",              // 0x10058bf4e len10
    "Conversation-Id",         // 0x10058f209 len15
    "X-Codex-Installation-Id", // 0x100595416 len23
    "X-Codex-Window-Id",       // 0x100590b05 len17
    "User-Agent",              // 0x10058bed6 len10
    "Originator",              // 0x10058bf58 len10
    "Openai-Beta",             // 0x10058ca5e len11
}

func connectionKey(rawURL, proxyKey string, accountID int64, header http.Header) string {
    h := sha256.New()                          // fips140/sha256 Digest.Reset @0x1005276c4
    for _, name := range connHeaders {         // 循环 9 次 cmp x0,#9 @0x1005277ec
        v := strings.TrimSpace(header.Get(name)) // MIMEHeader.Get @0x10052778c + TrimSpace
        // concatbyte4(lower, "=", v, "\n") @0x1005277bc；分隔符 0x1005c5f88="="、0x1005c5af8="\n"
        h.Write([]byte(strings.ToLower(name) + "=" + v + "\n"))
    }
    sum := hex.EncodeToString(h.Sum(nil))      // 手写 hex 循环，表 0x10058fd46 "0123456789abcdef"
    // concatstrings 7 段 @0x100527938，分隔符 0x1005c5e10="|"
    return strconv.FormatInt(accountID, 10) + "|" + proxyKey + "|" + rawURL + "|" + sum
}
```

要点：
- 头名 **转小写后** 参与，值 TrimSpace 后参与 —— key 对大小写稳定。
- `proxyKey` 是 transport 层返回的第三返回值（见 Acquire）——**不同出口代理永不复用同一连接**。
- 这 9 个头正是 OpenAI 上游判定"连接身份"的头（鉴权 + Codex 客户端指纹 + beta 版本），
  与子协议 `websocket-v2` 一起构成上游会话亲和的完整输入。

### stickyKey(accountID int64, responseID string) string
`0x100527980-0x100527a10`

```go
func stickyKey(accountID int64, responseID string) string {
    // concatstring3 @0x1005279dc，分隔符 "|"
    return strconv.FormatInt(accountID, 10) + "|" + strings.TrimSpace(responseID)
}
```

### closeConn(ws *websocket.Conn)
`0x100527a10-0x100527a80`

```go
func closeConn(ws *websocket.Conn) {
    if ws == nil { return }
    ws.Close(websocket.StatusCode(1000), "") // 优雅关闭 status=1000，reason="" @0x100527a3c
    ws.CloseNow()                            // 立即底层关闭 @0x100527a44
}
```

### func New / 三个包级构造
`New` 在 0x10052573 之前的地址（见 funcs 表 0x100525730 为 Apply；New 实际位于
transport 包外的 wsbridge 段首）——`New(cfg, transport)` 初始化 mu/cfg/transport/三个空 map。
**[推测：具体在 0x100525700 附近被内联进 pluginserver.New]**

### (*Pool).config() Config
`0x1005267c0-0x100526900`

```go
func (p *Pool) config() (cfg Config) {
    p.mu.Lock()
    defer p.mu.Unlock()          // deferwrap1 @0x100527a80
    cfg = p.cfg                  // 168 字节值拷贝（0x100526888 q寄存器批量拷贝）
    return
}
```
读配置也走同一把锁 —— 与 Apply 的配置热替换互斥。

### (*Pool).Apply(cfg Config)
`0x100525730-0x100525ab0` —— 配置热替换 + 全量排水

```go
func (p *Pool) Apply(cfg Config) {
    p.mu.Lock()
    var conns []*conn
    for c := range p.all {          // 遍历 map+0xc8，收集 key（*conn）
        conns = append(conns, c)
    }
    p.cfg = cfg                     // 168 字节 wbMove 拷入 +0x8
    p.idle = make(...)              // 三个全新空 map：+0xb8/+0xc0/+0xc8
    p.sticky = make(...)            //   （makemap_small ×3 @0x100525968-0x1005259ec）
    p.all = make(...)
    for _, c := range conns {       // 持锁标记 removed —— 让并发 removeLocked 幂等空转
        c.removed = true            // strb 1, [c+0x21] @0x100525a04
    }
    p.mu.Unlock()
    for _, c := range conns {       // 锁外逐个关闭
        closeConn(c.ws)             // 0x100526a74
    }
}
```

### (*Pool).Acquire —— 核心决策树
`0x100525ab0-0x1005267c0`

签名（从寄存器流还原）：
```go
func (p *Pool) Acquire(ctx context.Context, rawURL string, header http.Header,
    accountID int64, proxyURL string, prevResponseID string) (*Lease, error)
```
参数证据：x1,x2=ctx（0x100525d8c WithTimeout 用）；x3,x4=rawURL（喂 connectionKey 与 dial）；
x5=header；x6=accountID(int64，进 connectionKey/stickyKey/conn+0x18)；
x8,x9=proxyURL（喂 transport.Acquire）**[推测]**；x10,x11=prevResponseID（喂 stickyKey）。

```go
func (p *Pool) Acquire(ctx context.Context, rawURL string, header http.Header,
    accountID int64, proxyURL, prevResponseID string) (*Lease, error) {

    if p == nil || p.transport == nil { // 0x100525afc
        return nil, errors.New("WebSocket 连接池未初始化") // 0x10059c1b6
    }
    httpClient, releaseTransport, proxyKey, err :=
        p.transport.Acquire(accountID, proxyURL) // 0x100525b40；4 返回值
        //   x0=client, x1=releaseTransport(闭包,defer 调用), x2,x3=proxyKey, x4,x5=err
    if err != nil { return nil, err }            // 0x100525e44
    defer releaseTransport()                     // [sp+0x358] blr @0x100526064 等出口

    key := connectionKey(rawURL, proxyKey, accountID, header) // 0x100525b68

    p.mu.Lock()
    p.cleanupExpiredLocked(time.Now())           // 顺带惰性清理 0x100525be4

    // ---- 路径 1：会话粘性命中 ----
    if prevResponseID != "" {                    // 0x100525bec cbnz [0x3d0]
        sk := stickyKey(accountID, prevResponseID) // 0x100525c04
        if c, ok := p.sticky[sk]; ok {           // mapaccess1_faststr(+0xc0)
            if !c.inUse && !c.removed &&         // +0x20/+0x21 检查 0x100525c34-0x100525c48
                c.key == key && len(c.key) == len(key) { // memequal 0x100525c78
                c.inUse = true                   // 0x100525c94
                goto checkout                    // 从 idle[key] 切除该 conn
            }
        }
    }

    // ---- 路径 2：空闲复用（取 slice 末尾 = 最近归还的 MRU）----
    if idle := p.idle[key]; len(idle) > 0 {      // 0x100525ce8
        c := idle[len(idle)-1]                   // 0x100525e04 取最后一个
        c.inUse = true                           // 0x100525e18
        goto checkout
    }
    p.mu.Unlock()

    // ---- 路径 3：新拨号 ----
    cfg := p.config()
    dialCtx, cancel := context.WithTimeout(ctx, cfg.dialTimeoutSeconds*time.Second)
    defer cancel()                               // [sp+0x360]

    hdr := http.Header{}                          // 克隆 header（mapIter+mapassign）
    for k, vv := range header { hdr[k] = vv }     // 0x100525dbc-0x100526158

    conn, err := websocket.dial(dialCtx, rawURL, &websocket.DialOptions{
        HTTPClient: httpClient,  // 0x100526174 stp（DialOptions+0x0）
        HTTPHeader: hdr,         // DialOptions+0x8
        // DialOptions+0x38 置 1（0x100526188）—— CompressionMode 或类似开关 [推测]
    })
    if err != nil {
        // 0x1005261b0：若错误对象携带响应头（err+0x38 → 内部指针 → http.Header），
        // 过滤/克隆一份随错误路径透传（供上层看到 401/429 的响应头）[推测：字段链未完全复原]
        return nil, err
    }
    // 0x10052622c：对 conn 内部状态做原子标记（stlr；疑似 SetReadLimit 相关）[推测]

    c := &conn{                                  // 0x100526260 mallocgc(0x48)
        ws:      conn,
        key:     key,
        account: accountID,
        inUse:   true,                           // 0x1005262b4
        idleSince: time.Now(),                   // 0x1005262b8
        stickyKeys: make(map[string]struct{}),   // makemap_small 0x100526258
    }
    p.mu.Lock()
    p.all[c] = struct{}{}                        // mapassign_fast64ptr 0x100526368
    p.mu.Unlock()
    return &Lease{pool: p, conn: c}, nil         // 0x1005263f8 mallocgc(0x20)

checkout: // （路径 1/2 共用，仍在锁内）
    idle := p.idle[c.key]
    for i, x := range idle { if x == c {          // 线性找指针 0x1005265a0
        idle = append(idle[:i], idle[i+1:]...)    // 保序删除（typedslicecopy）
        break } }
    if len(idle) == 0 { delete(p.idle, c.key) } else { p.idle[c.key] = idle }
    p.mu.Unlock()
    return &Lease{pool: p, conn: c}, nil          // 0x1005266e0
}
```

### (*Pool).checkoutLocked
函数名存在于符号表（`(*Pool).checkoutLocked`），反汇编中被内联进 Acquire 的
checkout 段（0x1005265a0-0x10052669c 的"从 idle slice 切除"循环即其内联体）。

### (*Pool).cleanupExpiredLocked(now time.Time)
`0x100526900-0x100526bc0` —— 仅在 Acquire 入口持锁时惰性调用，**无后台定时器**

```go
func (p *Pool) cleanupExpiredLocked(now time.Time) {
    timeout := p.cfg.idleTimeoutSeconds * time.Second // [pool+0x28]×1e9
    if timeout <= 0 { return }                        // 0x100526938 未启用即返回
    var expired []*conn
    for c := range p.all {
        if c.inUse || c.removed { continue }          // +0x20/+0x21
        if now.Sub(c.idleSince) > timeout {           // time.Time.Sub 0x100526a18
            expired = append(expired, c)
        }
    }
    for _, c := range expired {
        p.removeLocked(c)
        go closeConn(c.ws)      // newproc+gowrap1 @0x100527af0 —— 锁外异步关
    }
}
```

### (*Pool).removeLocked(c *conn)
`0x100526bc0-0x100526e40` —— 幂等摘除（不关连接，只摘簿记）

```go
func (p *Pool) removeLocked(c *conn) {
    if c == nil || c.removed { return }          // 0x100526bdc
    c.removed = true                              // 置位即幂等门
    delete(p.all, c)                              // mapdelete_fast64
    if idle, ok := p.idle[c.key]; ok {            // 从 idle[key] 尾部向前找
        for i := len(idle) - 1; i >= 0; i-- {     // 0x100526c4c tbnz #63（负索引退出）
            if idle[i] == c {
                idle = append(idle[:i], idle[i+1:]...) // 保序删除
                break
            }
        }
        if len(idle) == 0 { delete(p.idle, c.key) } else { p.idle[c.key] = idle }
    }
    for sk := range c.stickyKeys {                // 清理指向本 conn 的粘性索引
        if cur, ok := p.sticky[sk]; ok && cur == c {
            delete(p.sticky, sk)
        }
    }
}
```

### (*Pool).release(c *conn, sticky string, broken bool)
`0x100526e40-0x1005271a0` —— Lease 归还的唯一入口

```go
func (p *Pool) release(c *conn, sticky string, broken bool) {
    if p == nil || c == nil { return }
    p.mu.Lock()
    if c.removed { p.mu.Unlock(); return }        // 已被摘除则空转
    if broken || p.cfg.maxIdlePerKey <= 0 {       // 0x100526f30 tbnz w4 / [pool+0x30]
        p.removeLocked(c)
        p.mu.Unlock()
        closeConn(c.ws)                           // 0x100526f90 —— 同步关
        return
    }
    // ---- 可复用：归还 idle 池 ----
    c.inUse = false                               // 0x100526fa0
    c.idleSince = time.Now()                      // 0x100526fa4
    p.idle[c.key] = append(p.idle[c.key], c)      // 0x100526fe0 append
    if sk := strings.TrimSpace(sticky); sk != "" { // 0x100527074
        key := stickyKey(c.account, sk)           // 0x100527090
        p.sticky[key] = c                         // 粘性索引指向该连接
        c.stickyKeys[key] = struct{}{}            // 反向登记，供 removeLocked 清理
    }
    p.pruneKeyLocked(c.key)                       // 0x100527110 —— 立即执行上限裁剪
    p.mu.Unlock()
}
```

### (*Pool).pruneKeyLocked(key string)
`0x1005271a0-0x100527380` —— 每 key 空闲上限

```go
func (p *Pool) pruneKeyLocked(key string) {
    idle := p.idle[key]
    max := p.cfg.maxIdlePerKey                    // [pool+0x30]
    if int64(len(idle)) <= max { return }
    excess := len(idle) - int(max)
    sorted := append([](*conn)(nil), idle...)     // convTslice 拷贝
    sort.Slice(sorted, func(i, j int) bool {      // func1 @0x100527b70
        return sorted[i].idleSince.Before(sorted[j].idleSince) // 最久空闲在前
    })
    for _, c := range sorted[:excess] {           // 只裁最旧的 excess 个
        p.removeLocked(c)
        go closeConn(c.ws)                        // gowrap1 @0x100527b30 异步关
    }
}
```

### (*Lease).Write / Read
`0x100527380-0x100527580`

```go
func (l *Lease) Write(ctx context.Context, data []byte) error {
    if l == nil || l.conn == nil || l.conn.ws == nil {
        return errors.New("WebSocket 连接为空")     // 0x10059467d len22
    }
    return l.conn.ws.Write(ctx, websocket.MessageText, data) // x3=1(Text) 0x1005273c8
}

func (l *Lease) Read(ctx context.Context) ([]byte, error) {
    if l == nil || l.conn == nil || l.conn.ws == nil {
        return nil, errors.New("WebSocket 连接为空")
    }
    typ, data, err := l.conn.ws.Read(ctx)          // coder/websocket.(*Conn).Read
    if err != nil { return nil, err }
    if typ != websocket.MessageText && typ != websocket.MessageBinary { // cmp #1/#2
        return nil, errors.New("上游返回未知 WebSocket 帧") // 0x10059cfd4 len32
    }
    return data, nil
}
```
消息大小上限（max_websocket_message_bytes）不在 Lease 层 —— 由调用方通过
websocket 的 SetReadLimit 类机制施加 **[推测：对应 Acquire 成功路径 0x10052622c 的原子写]**。

### (*Lease).Release(sticky string) / MarkBroken()
`0x100527580-0x100527660`

```go
func (l *Lease) Release(sticky string) {
    if l == nil { return }
    l.once.Do(func() { p.release(c, sticky, false) }) // func1 @0x100527bf0
}

func (l *Lease) MarkBroken() {
    if l == nil { return }
    l.once.Do(func() { p.release(c, "", true) })      // func1 @0x100527c40
}
```
两者共用同一 `sync.Once` —— Release 后 MarkBroken 无效（反之亦然）。

## 4. 连接生命周期状态机

```
                 ┌────────────────────────────────────────────┐
                 │ Acquire 路径3: websocket.dial(WithTimeout)  │
                 └──────────────────┬─────────────────────────┘
                                    ▼
   ┌──────────┐  inUse=true   ┌──────────┐
   │ 新建 conn │──────────────▶│ CHECKOUT │────────────────────────┐
   └──────────┘               │ (在用)    │                         │
        ▲                     └────┬─────┘                         │
        │                          │ Release(sticky)               │ MarkBroken() / 首事件前失败
   idle[key] append                │ broken=false                 ▼
        │                          ▼                         removeLocked
   ┌────┴─────┐   Acquire 路径2   ┌──────────┐                + closeConn(1000)
   │  IDLE    │◀─────────────────│ RETURNED │                      ▲
   │ idleSince│                  │ inUse=f  │                      │
   └────┬─────┘  inUse=true(路径2 checkout) └──────────┘           │
        │                                                            │
        │  Acquire 路径1: sticky[sk] 命中且 key 匹配 ────checkout────┘│
        │                                                            │
        ├─ cleanupExpiredLocked: now-idleSince>idleTimeout ──────────┤
        ├─ pruneKeyLocked: 同 key 空闲数 > max 且最旧 ────────────────┤
        └─ Apply(新配置): 全量 removed=true + 换新 map ───────────────┘
```

关键设计：
1. **粘性优先于 MRU**：带 prevResponseID 的请求先查 sticky 索引（且要求 conn.key
   仍等于当前 connectionKey —— 身份漂移则放弃粘性），保证上游会话状态不丢。
2. **一切摘除幂等**：removed 标志位让 removeLocked / release / cleanup / Apply 并发安全。
3. **关连接永远在锁外**：cleanup/prune 用 `go closeConn`，release 的 broken 分支同步关
   （此时不持锁）；Apply 先标记后锁外关。
4. **上限是按 key 而非按账号**：key 已含 accountID+proxy+URL+9 头指纹，等价于
   「每(账号×代理×地址×客户端指纹)组合」的空闲上限（UI 名为 per_account）。
5. **惰性清理**：无后台 goroutine，每次 Acquire 顺带扫过期，零常驻开销。

## 5. 与其他包的接口

| 方向 | 调用 | 说明 |
|---|---|---|
| 入 | pluginserver.Forward → Acquire | 传 ctx/rawURL/headers/accountID/proxyURL/prevResponseID |
| 入 | pluginserver.ApplyConfig → Apply | 配置热替换（含排水） |
| 出 | transport.Pool.Acquire → (client, releaseFn, proxyKey, err) | HTTP 客户端按账号代理解析；proxyKey 参与连接身份 |
| 出 | coder/websocket.dial / Conn.Read / Write / Close | 子协议 websocket-v2、OpenAI-Beta 头由调用方注入 header |

## 6. 错误文案速查

| 地址 | 文案 |
|---|---|
| 0x10059c1b6 | `WebSocket 连接池未初始化` |
| 0x10059467d | `WebSocket 连接为空` |
| 0x10059cfd4 | `上游返回未知 WebSocket 帧` |
