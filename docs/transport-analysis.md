# `internal/transport` 包逆向还原

> 来源：`openai-ws-sse-accelerator.s2plugin` → `runtimes/darwin-arm64/plugin`（Go 1.27.0, arm64, `-trimpath -s -w`）
> 反汇编存档：`../disasm/transport.annot.s`（已用 pclntab 注释全部 `bl/b` 调用目标）
> 本文所有地址均为 darwin-arm64 二进制虚拟地址；标注 [推测] 的为反汇编推断、[推测-高置信] 为多证据交叉确认。

## 0. 包职责

出站 HTTP 传输层：维护 **按「账号 ID + 解析后代理 URL」分桶** 的 `*http.Transport`/`*http.Client` 缓存池，支持：

- 三种代理模式（由 `pluginconfig.Config.ResolveProxy` 解析：`account` 跟随账号代理 / `disabled` / `fixed` 固定代理）
- http/https/socks5/socks5h 四种代理解析
- LRU 驱逐（池满时回收"最久未使用且当前空闲"的 transport）
- 配置热更新（原子整体替换 state，旧 transport 关闭空闲连接）
- 可选强制 HTTP/2（PingTimeout=10s、ReadIdleTimeout=5s 的激进 keepalive）

被 `pluginserver.forwardHTTP`（HTTP 回退路径）和 `wsbridge`（WebSocket 拨号）消费。

## 1. 结构体还原

### `Pool`（8 字节，`New` 在 0x100518490 分配 8 字节）

```go
type Pool struct {
    ptr atomic.Pointer[state]   // 整体原子替换；二进制实例化了
}                               // Load/Store/Swap/CompareAndSwap 四个包装
// 证据：0x100519900-0x1005199e0 有完整的
//   sync/atomic.(*Pointer[...transport.state]).{CompareAndSwap,Swap,Store,Load}
//   泛型实例化；New 用 StorePointer(0x10007e110)，Apply 用 SwapPointer(0x10007e150)
```

### `state`（184 = 0xB8 字节；类型描述符 0x100c25278 实测 size=184）

```go
type state struct {
    cfg         pluginconfig.Config  // +0x000 .. +0x0A7（168 字节，值拷贝）
    mu          sync.Mutex           // +0x0A8（CAS 快路径 + lockSlow，见 Acquire 0x100518944）
    transports  map[string]*entry    // +0x0B0（mapaccess/mapassign/mapdelete_faststr,
}                                    //        key 类型 = string）
```

### `entry`（32 = 0x20 字节；类型描述符 0x100c35710 实测 size=32）

```go
type entry struct {
    client   *http.Client   // +0x00 —— &http.Client{Transport: tr}
    tr       *http.Transport // +0x08 —— 驱逐/关闭时直接对它调 CloseIdleConnections
    lastUsed atomic.Int64   // +0x10 —— time.Now().UnixNano()，release-store 写入
    refs     atomic.Int64   // +0x18 —— 在用计数（Acquire +1，release -1；0 = 空闲）
}
```

`client` 字段证据链 [推测-高置信]：
- Acquire 建新条目时（0x100518b98-0x100518c04）：先分配 32B entry，再分配 **48B** 对象（类型 0x100c35590 实测 size=48），写入 `[+0]=itab`（0x100c77ec0 附近，即 `(*http.Transport, http.RoundTripper)` 接口表）、`[+8]=tr`，即 `&http.Client{Transport: tr}`（Go 1.27 的 http.Client 为 48 字节，其余字段零值）；
- `pluginserver.forwardHTTP` 在 0x10052ad3c **直接调用 `net/http.(*Client).do`**（0x1003bd980），确认返回给上层的是 `*http.Client`。

## 2. map 键格式

```
key = strconv.FormatInt(accountID, 10) + "|" + resolvedProxyURL
```

证据（Acquire 0x1005188bc-0x1005188ec）：
- `internal/strconv.FormatInt(x1, 10)`（x1 = Acquire 第 1 参数，int64 账号 ID）
- `runtime.concatstring3` 拼 3 段：FormatInt 结果 + 1 字节常量 `0x1005c5e10` + 解析后代理 URL
- `0x1005c5e10` 处字节 = `"|"` ✓

即：**同一账号、同一出站代理共用一个 transport；不同代理（如账号各自代理）分桶。**

## 3. 逐函数还原

### 3.1 `func New(cfg Config) *Pool` — 0x100518490

```go
func New(cfg Config) *Pool {
    p := &Pool{}
    p.ptr.Store(newState(cfg))   // newState 未单列符号（被内联）：
    return p                     //   s := new(state); s.cfg = cfg;
}                                //   s.transports = make(map[string]*entry); return s
```
证据：mallocgc(8)→Pool；newobject(state 类型 0x100c25278)；拷贝 0xA8 字节 cfg（5×`ldp/stp q16,q17` + 8 字节）；`makemap_small` 存到 +0xB0；`atomic.StorePointer`。

### 3.2 `func (p *Pool) Apply(cfg Config)` — 0x1005185b0（配置热更新）

```go
func (p *Pool) Apply(cfg Config) {
    old := p.ptr.Swap(newState(cfg))   // 先换新，再收拾旧的
    if old != nil {
        old.closeIdle()                // 旧 transport 全部 CloseIdleConnections
    }
}
```
证据：同 New 的 state 构造 → `sync/atomic.SwapPointer`（0x10007e150）→ `cbz x0` 判空 → `bl (*state).closeIdle`。

### 3.3 `func (p *Pool) Config() Config` — 0x1005186d0

```go
func (p *Pool) Config() Config {
    if s := p.ptr.Load(); s != nil {
        return s.cfg
    }
    return <默认零值 Config>   // 模板 @0x100af2a38（0xA8 字节）+ 现场 makemap_small
}                              // 即零值 Config 且 map 字段非 nil
```
证据：`ldar x0, [x0]`（acquire-load）判空；命中则 0xA8 字节拷出；未命中从 rodata 模板拷贝并 `makemap_small` 初始化其中 map 类型字段 [推测：对应 `pluginconfig` 里 map 字段的零值安全]。

### 3.4 `func (p *Pool) Acquire(accountID int64, maxConnsHint int32, proxyURL string) (*http.Client, func(), string, error)` — 0x100518800

```go
func (p *Pool) Acquire(accountID int64, maxConnsHint int32, proxyURL string) (*http.Client, func(), string, error) {
    s := p.ptr.Load()
    if s == nil {
        return nil, nil, "", errors.New("传输池尚未初始化")        // 0x1005961bd, 24B
    }
    resolved, err := s.cfg.ResolveProxy(proxyURL)                  // → (string, error)
    if err != nil { return nil, nil, "", err }

    key := strconv.FormatInt(accountID, 10) + "|" + resolved
    now := time.Now().UnixNano()                                   // 内联 wall/mono 换算

    s.mu.Lock()
    if e := s.transports[key]; e != nil {                          // mapaccess1_faststr
        e.lastUsed.Store(now)                                      // stlr
        e.refs.Add(1)
        s.mu.Unlock()
        release := releaseOnce(e)                                  // 见下
        return e.client, release, resolved, nil
    }
    // miss：
    if len(s.transports) >= <cfg+0x40 上限> {                       // map header count vs state+0x40
        if !s.evictOldestIdleLocked() {                            // 驱逐失败：
            s.mu.Unlock()
            return nil, nil, "",
                errors.New("连接池缓存已满且当前没有可回收连接")     // 0x1005ab968, 51B
        }
    }
    tr, err := buildTransport(&resolved, maxConnsHint, s.cfg)      // ldrsw hint
    if err != nil { s.mu.Unlock(); return nil, nil, "", err }

    e := &entry{client: &http.Client{Transport: tr}, tr: tr}
    s.transports[key] = e                                          // mapassign_faststr
    e.lastUsed.Store(now)
    e.refs.Add(1)
    s.mu.Unlock()
    release := releaseOnce(e)
    return e.client, release, resolved, nil
}

// release 闭包（0x100519700 = Acquire.func1, 0x100519750 = func1.1）：
func releaseOnce(e *entry) func() {
    var once sync.Once
    return func() {
        once.Do(func() {                     // 幂等：多次调用只生效一次
            e.lastUsed.Store(time.Now().UnixNano())
            e.refs.Add(-1)
        })
    }
}
```
证据要点：
- 空 state 错误串 `"传输池尚未初始化"`（0x1005961bd）；
- `Config.ResolveProxy` 调用（0x100513b60，值接收者、state 内 cfg 整体拷到栈传参）；
- `FormatInt`+`concatstring3`+`"|"`；
- 锁 = state+0xA8 的 `sync.Mutex`（CAS 快路径 + `internal/sync.(*Mutex).lockSlow` 0x10008b3d0 / `unlockSlow` 0x10008b740）；
- `mapaccess1_faststr`/`mapassign_faststr`（类型 0x100b84798 = map[string]*entry）；
- `stlr`（release-store）写 lastUsed、`ldaddal/ldxr-stlxr` 原子加减 refs；
- release 闭包 = 0x18 字节 funcval{fn=Acquire.func1, *sync.Once(独立 newobject), *entry}，func1 再借 `sync.(*Once).doSlow` 调 func1.1；
- 错误串 `"连接池缓存已满且当前没有可回收连接"`（0x1005ab968，51 字节）。

### 3.5 `func (p *Pool) Probe(cfg Config, svc <接口>) error` — 0x100518e00 [部分推测]

```go
func (p *Pool) Probe(cfg Config, svc <接口>) error {   // svc: itab+data 两寄存器传参，
    s := p.ptr.Load()                                   //   调用 itab.fun[1](0x100518f34)
    if s == nil {                                       //   与 fun[2](0x100518f5c)
        return errors.New("传输池尚未初始化")           //   —— 疑为 TestConfig 的探活回调
    }                                                   //   / HostService 相关接口 [推测]
    resolved, err := s.cfg.ResolveProxy("")             // 空代理 URL
    if err != nil { return err }

    tr, err := buildTransport(&resolved, 1, cfg)        // hint = 1
    if err != nil { return err }
    tr.CloseIdleConnections()                           // 抛弃式：仅验证"这套配置能建出 transport"

    ch := svc.方法1(...)                                // fun[1]，返回 chan
    if v, ok := <-ch; ok {                              // runtime.selectnbrecv(0x100016da0)
        return svc.方法2(v)                             // fun[2]
    }
    return nil
}
```
证据：空 state 同款错误串；`ResolveProxy` 两次栈拷贝传值；`buildTransport` 第二参数字面 1；`net/http.(*Transport).CloseIdleConnections`（0x1003db6b0）；对第二个参数结构体 +0x20/+0x28 取函数指针 `blr` 调用；`selectnbrecv` 非阻塞收 chan。方法名与接口类型待 pluginserver/TestConfig 一侧对齐 [推测]。

### 3.6 `func (s *state) closeIdle()` — 0x100519000

```go
func (s *state) closeIdle() {
    s.mu.Lock()
    defer s.mu.Unlock()                  // deferwrap1 = 0x100519810（unlock 慢路径）
    for _, e := range s.transports {     // mapIterStart/mapIterNext
        e.tr.CloseIdleConnections()      // 注意用的是 entry+0x08 的 tr
    }
}
```

### 3.7 `func (s *state) evictOldestIdleLocked() bool` — 0x100519130（LRU 驱逐）

```go
func (s *state) evictOldestIdleLocked() bool {
    n := len(s.transports)                              // map header count
    type candidate struct {
        key      string                                 // 24B 元素：{str(8), len(8), lastUsed(8)}
        lastUsed int64
    }
    candidates := make([]candidate, 0, n)               // makeslice(0x100c0fda0, 0, n)
    for k, e := range s.transports {
        if e.refs.Load() == 0 {                         // ldar entry+0x18；非 0 = 在用，跳过
            candidates = append(candidates,
                candidate{key: k, lastUsed: e.lastUsed.Load()})  // ldar entry+0x10
        }
    }
    if len(candidates) == 0 {
        return false
    }
    sort.Slice(candidates, func(i, j int) bool {        // evictOldestIdleLocked.func1
        return candidates[j].lastUsed > candidates[i].lastUsed  // 最旧在前
    })
    victim := candidates[0].key
    e := s.transports[victim]
    delete(s.transports, victim)                        // mapdelete_faststr
    e.tr.CloseIdleConnections()                         // entry+0x08
    return true
}
```
证据：闭包 0x100519880（func1）按元素 +0x10（lastUsed）做 `cset gt` 比较；驱逐取 `candidates[0]`（排序后最旧者）；`convTslice` + `sort.Slice`（0x10012f3a0）。

### 3.8 `func buildTransport(proxyURL *string, maxConnsHint int32, cfg Config) (*http.Transport, error)` — 0x100519360

```go
func buildTransport(proxyURL *string, maxConnsHint int32, cfg Config) (*http.Transport, error) {
    dialer := &net.Dialer{
        Timeout:    cfg.<+0x08 秒> * time.Second,        // dial_timeout_seconds
        KeepAlive:  cfg.<+0x70 秒> * time.Second,        // net.Dialer+0x40
    }
    perHostCap := cfg.<+0x58>                            // 基线 int
    if maxConnsHint > 0 {
        perHostCap = max(perHostCap, int64(maxConnsHint)*4)  // csel；hint<=0 不动
    }

    tr := &http.Transport{
        DialContext:         dialer.DialContext,          // +0xB8：闭包{fn=0x1003f0fa0, dialer}
        TLSClientConfig:     &tls.Config{MinVersion: tls.VersionTLS12},
                                                           // +0xD8；tls.Config+0x108 = 0x0303=771
        <tr+0xF0 int>        = cfg.<+0x48>,               // 未经 *1e9 的原始 int
        <tr+0xF8 int>        = cfg.<+0x50>,               // 同上
        <tr+0x100 int>       = perHostCap,                // MaxIdleConnsPerHost 方向 [推测]
        IdleConnTimeout:     cfg.<+0x68 秒> * time.Second,   // +0xE0 *1e9
        <tr+0x108 Duration>  = cfg.<+0x60 秒> * time.Second, // TLSHandshakeTimeout/
    }                                                      // ResponseHeaderTimeout 之一 [推测]
    // 另有 tr+0x40 = cfg.<+0x78 秒>*1e9（Dialer 侧第二个 Duration 字段）

    if proxyURL != nil {
        switch u.Scheme {                                  // 逐字节内联比较
        case "http", "https":                              // 4/5 字节 + 0x73='s'
            tr.Proxy = func() (*url.URL, error) {          // +0xA8：闭包{fn=0x1003e8680, url字符串}
                return url.Parse(*proxyURL)
            }
        case "socks5", "socks5h":                          // "sock"+"s5"[+"h"]
            if err := proxyutil.ConfigureTransportProxy(tr, *proxyURL); err != nil {
                return nil, err                            // sub2api 内部包
            }
        default:
            return nil, fmt.Errorf("不支持的代理协议 %q", u.Scheme)   // 0x10059871a, 27B
        }
    }

    if cfg.<+0x78 bool> {                                  // ForceAttemptHTTP2
        t2, err := http2.ConfigureTransports(tr)          // golang.org/x/net/http2
        if err != nil { return nil, err }                  // configureTransports 0x100400710
        t2.<+0x48> = 10 * time.Second                      // 0x2540be400 = 10e9 ns
        t2.<+0x50> = 5 * time.Second                       // 0x12a05f200 = 5e9 ns
    }                                                      // PingTimeout / ReadIdleTimeout [推测]
    return tr, nil
}
```

字节级证据：
- 秒→Duration：`mov x2, #0xca00; movk x2, #0x3b9a, lsl #16` = 0x3b9aca00 = **1e9**，五处 `mul`；
- scheme 内联比较：len==4→`0x70747468`="http"；len==5→+"s"；len==6→`"sock"`(0x6b636f73)+"s5"(0x3573)；len==7→再 +"h"(0x68)；
- `github.com/Wei-Shaw/sub2api/internal/pkg/proxyutil.ConfigureTransportProxy`（0x100517fa0）— 上游仓库 `backend/internal/pkg/proxyutil` 可对照源码；
- `golang.org/x/net/http2.configureTransports` 直接调用（绕过 `http2.ConfigureTransports` 的接口包装）；
- hint 语义（`max(hint*4, base)`）来自 Probe 传 1（→ 至少 4）与 Acquire 透传 int32。

### 3.9 `runtime.writeBarrier` 相关说明

各方法入口的 `ldrsb x27, [x0]` + `ldrb w4, [x27, #0x490]`（0x100d2b000+0x490 = `runtime.writeBarrier`）与 `gcWriteBarrier2/3/4` 是 GC 写屏障模板，非业务逻辑，还原时可忽略。

## 4. 并发模型小结

- **读路径无锁**：`p.ptr.Load()`（`ldar` acquire-load）拿不可变 state 快照；
- **map 变更全部在 `state.mu` 内**（Acquire miss 建桶 / evict / closeIdle）；
- **lastUsed/refs 是原子量** → 命中路径只是"锁内查表 + 两个原子操作"；
- **热更新 = 整体 Swap**，旧 state 的活跃请求继续用旧 entry（引用在 caller 手里），只有空闲连接被立即关闭 —— 无缝换配置。

## 5. 供 pluginserver / pluginconfig 两侧对齐的接口签名（最终版）

```go
func New(cfg pluginconfig.Config) *Pool
func (p *Pool) Apply(cfg pluginconfig.Config)
func (p *Pool) Config() pluginconfig.Config
func (p *Pool) Acquire(accountID int64, maxConnsHint int32, proxyURL string)
    (client *http.Client, release func(), resolvedProxy string, err error)
func (p *Pool) Probe(cfg pluginconfig.Config, svc <接口>) error   // [svc 类型待对齐]
func buildTransport(proxyURL *string, maxConnsHint int32, cfg pluginconfig.Config)
    (*http.Transport, error)
```

### Config 字段偏移速查（由 transport 侧引用推出，命名待 pluginconfig 侧确认）

| Config 偏移 | 用途（transport 侧） | 对应 UI 字段猜测 |
|---|---|---|
| +0x08 秒 | net.Dialer.Timeout | dial_timeout_seconds |
| +0x40 int | 池内 entry 数上限 | （内部，非 UI） |
| +0x48 int | tr+0xF0 | （内部） |
| +0x50 int | tr+0xF8 | （内部） |
| +0x58 int | per-host 上限基线 | （内部） |
| +0x60 秒 | tr+0x108 Duration | （内部） |
| +0x68 秒 | tr+0xE0 Duration（IdleConnTimeout 方向） | （内部） |
| +0x70 秒 | net.Dialer.KeepAlive | （内部） |
| +0x78 bool | 强制 HTTP/2 | （内部） |
