# pluginserver 包逆向还原文档

> 分析对象：`openai-ws-sse-accelerator.s2plugin` v0.2.2 darwin-arm64 二进制
> 反汇编存档：`disasm/pluginserver.annot.s`（含 552 个已解析调用点）、`disasm/main.annot.s`
> 方法：pclntab 函数表恢复 + llvm-objdump 反汇编 + ADRP/ADD 字符串常量解析 + rodata dump

置信度标记：无标记 = 从指令直接确认；`[推测]` = 语义合理但寄存器映射存在歧义。

---

## 1. 包结构与函数清单

```
internal/pluginserver/
├── server.go    New / (*Server) 全部 gRPC 方法 / Forward / forwardWebSocket /
│                forwardHTTP / buildHTTPRequest / websocketURL / parseEvent /
│                sendSSEEvent / sendEnd / receiveRequestBody / responseStart /
│                headersFromProto / headersToProto / removeHopByHop /
│                isHopByHopHeader(内联) / isTerminal(内联) / terminalReusable(内联) /
│                cloneHeader(内联) / publicError
└── (main.go 在 cmd/openai-ws-sse-accelerator/)
```

| 地址范围 | 函数 | 说明 |
|---|---|---|
| 0x100527c90 | New | 构造 Server，创建 transport/wsbridge 池 |
| 0x100527f20 | GetInfo | 静态元数据 |
| 0x100527fe0 | Health | 池非空即健康 |
| 0x1005280a0 | ValidateConfig | Parse + 返回归一化配置 |
| 0x1005281d0 | ApplyConfig | 原子替换配置并 Apply 到两个池 |
| 0x100528480 | TestConfig | 临时池 Probe 测延迟 |
| 0x100528740 | Forward | 主状态机 |
| 0x100529070 | config | RLock 下拷贝配置 |
| 0x1005291b0 | eligibleForWebSocket | WS 准入判定 |
| 0x100529420 | prepareWebSocketPayload | 请求体 JSON 改写 |
| 0x100529770 | forwardWebSocket | WS 转发主流程（最大） |
| 0x10052ab20 | forwardHTTP | HTTP 回退/直传 |
| 0x10052b460 | buildHTTPRequest | proto → http.Request |
| 0x10052b9f0 | websocketURL | scheme 替换 |
| 0x10052bc30 | parseEvent | WS 消息 → (type, id) |
| 0x10052bdd0 | sendSSEEvent | `data: ...\n\n` 帧发送 |
| 0x10052bfb0 | sendEnd | ForwardResponseEnd |
| 0x10052c0f0 | receiveRequestBody | 流式收 body |
| 0x10052c3d0 | responseStart | http.Response → proto Start |
| 0x10052c4b0 | headersFromProto | proto map → http.Header |
| 0x10052c8d0 | headersToProto | http.Header → proto map |
| 0x10052cca0 | removeHopByHop | 删逐跳头 |
| 0x10052cf70 | publicError | err.Error() 截断 512 |
| 0x10052d070 | forwardWebSocket.func1 | defer: 未完成则 MarkBroken |
| 0x10052d0b0 | forwardHTTP.deferwrap1 | defer resp.Body.Close() |
| 0x10052d120 | main.main | pluginv1.Serve(New()) |

---

## 2. Server 结构体推断

```go
type Server struct {
    mu  sync.RWMutex   // 偏移 0x00，0x18 字节（Go 1.27 RWMutex: w Mutex + 2 sema + int32 readerCount/readerWait）
    cfg pluginconfig.Config // 偏移 0x18，0xa8 字节（值拷贝，ApplyConfig 在写锁下整体替换）
    tp  *transport.Pool     // 偏移 0xc0 —— HTTP 客户端/代理池
    wsp *wsbridge.Pool      // 偏移 0xc8 —— WebSocket 连接池
}
```

证据：
- `ApplyConfig`（0x100528328）调用 `sync.(*RWMutex).Lock(s)`，随后把新 cfg 拷贝到 `s+0x18`，再依次 `tp.Apply(cfg)`、`wsp.Apply(cfg)`，最后 Unlock → 「配置已原子应用」。
- `Health`（0x100527ffc）`ldp x3,x4,[s,#0xc0]`，两指针均非 nil 才 healthy。
- `Forward`（0x10052876c）同样校验 `s.tp != nil && s.wsp != nil`，否则 `PLUGIN_NOT_READY`。
- Server 未内嵌 `UnimplementedTransportPluginServer`（结构体只有 0xd0 字节）；main.main 里 0x10 字节包装对象（[0]=方法表 0x100c7eab0，[8]=*Server）应当是满足完整 `TransportPluginServer` 接口（含未实现的 InitHostServices）的包装结构 `[推测：type service struct{ *Server; pluginv1.UnimplementedTransportPluginServer } 或等价]`。

`New()`：从 rodata 0x100af2a38 拷贝 0xa8 字节默认 Config（即 `pluginconfig.Default()` 常量折叠），`transport.New(cfg)`、构造 `wsbridge.Pool{cfg, 4 个 map}`。

---

## 3. main.main（0x10052d120）

```go
func main() {
    pluginv1.Serve(pluginserver.New())
}
```

与公开 `pkg/pluginapi/v1/runtime.go` 的 `Serve()` 完全对应：
- HandshakeConfig：ProtocolVersion=1，MagicCookieKey=`SUB2API_PLUGIN_MAGIC_COOKIE`，MagicCookieValue=`sub2api-plugin-v1`（rodata 0x100cebc80 模板 + 0x100598534/0x1005907e6 字符串直接验证）
- Plugins：`{"oauth_transport": &GRPCPlugin{Impl: …}}`（map key 0x10058f083 = "oauth_transport"，与 `pluginv1.TransportPluginName` 一致）
- GRPCServer = `plugin.DefaultGRPCServer`（0x100c81048）

该插件**不实现** `InitHostServices`、不实现 `HostBrokerReceiver`（pclntab 中无对应方法）→ 宿主服务（KV/ListAccounts）对本插件不可用。

---

## 4. gRPC 配置面方法

### GetInfo（0x100527f20）
```go
func (s *Server) GetInfo(ctx, _) (*pluginv1.GetInfoResponse, _) {
    return &pluginv1.GetInfoResponse{
        PluginId:           "local.sub2api.openai-ws-sse-accelerator", // 0x1005a3281, 39B
        PluginVersion:      "0.2.2",                                   // 0x1005874bf
        ProtocolVersion:    1,
        TransportApiVersion:1,
        Capabilities:       []string{"openai.oauth.outbound_transport.v1"}, // 0x10059ee14, 34B
    }, nil
}
```
（0x100000001 打包了两个 uint32=1,1。）

### Health（0x100527fe0）
```go
healthy := s.tp != nil && s.wsp != nil
message := "OpenAI OAuth WS→SSE 加速器就绪"   // 0x1005a1690, 37B
// 否则 "传输组件未初始化" (0x100595fad, 24B)
```

### ValidateConfig（0x1005280a0）
```go
cfg, normalized, err := pluginconfig.Parse(req.ConfigJson)
if err != nil {
    code, msg := publicError(err)  // 见 §10
    return &ValidateConfigResponse{Valid: false, Message: code+msg…}  // message 取 publicError 输出
}
return &ValidateConfigResponse{Valid: true, NormalizedConfigJson: normalized}, nil
```
`Parse` 返回三值：cfg(x0)、normalized []byte(x1,x2)、err(x3,x4)。

### ApplyConfig（0x1005281d0）
```go
cfg, _, err := pluginconfig.Parse(req.ConfigJson)
if err != nil { return &ApplyConfigResponse{Message: publicError(err)}, nil }
s.mu.Lock()
s.cfg = cfg            // 0xa8 字节整体替换
s.tp.Apply(cfg)
s.wsp.Apply(cfg)
s.mu.Unlock()
return &ApplyConfigResponse{Applied: true, Message: "配置已原子应用"}, nil // 0x10059399c
```

### TestConfig（0x100528480）
```go
cfg, _, err := pluginconfig.Parse(req.ConfigJson)
if err != nil { return {Success:false, Message: publicError(err)} }
pool := transport.New(cfg)          // 临时池，不动 s.tp
start := time.Now()
if err := pool.Probe(ctx); err != nil {
    return {Success:false, Message: publicError(err), LatencyMs: ms(time.Since(start))}
}
return {Success:true, LatencyMs: ms(time.Since(start))}   // /1e6（smulh 魔数除法 0x431b_d7b6_de82_34db>>18）
```

### config（0x100529070）
```go
func (s *Server) config() pluginconfig.Config {
    s.mu.RLock()
    defer s.mu.RUnlock()   // deferwrap1 @0x10052cff0
    return s.cfg
}
```

---

## 5. Forward 状态机（0x100528740）—— 核心路由

```go
func (s *Server) Forward(stream pluginv1.TransportPlugin_ForwardServer) error {
    if s == nil || s.tp == nil || s.wsp == nil {
        return sendForwardError(stream, "PLUGIN_NOT_READY", "传输组件未初始化", false)
    }
    req, err := stream.Recv()
    if err != nil {
        if errors.Is(err, io.EOF) {   // io.EOF 全局 @0x100ce2040
            return sendForwardError(stream, "PLUGIN_INVALID_REQUEST", "缺少请求元数据", false)
        }
        return err                    // gRPC 层错误，直接上抛
    }
    start := req.GetStart()           // oneof 类型断言 vs *ForwardRequest_Start(0x100c76ac0)
    if start == nil {
        return sendForwardError(stream, "PLUGIN_INVALID_REQUEST", "第一帧必须是请求元数据", false)
    }
    if start.Platform != "openai" || start.AccountType != "oauth" {   // [start+0x70]len=6 / [start+0x80]len=5
        return sendForwardError(stream, "PLUGIN_SCOPE_MISMATCH", "插件仅处理 OpenAI OAuth 账号", false)
    }
    cfg := s.config()
    body, err := receiveRequestBody(stream, start.HasBody, cfg.MaxRequestBodyBytes) // [start+0x98], cfg+0x38
    if err != nil {
        return sendForwardError(stream, "PLUGIN_REQUEST_BODY", publicError(err), false)
    }
    if eligibleForWebSocket(start, body, cfg) {
        started, err := s.forwardWebSocket(stream, start, body, cfg)
        switch {
        case err == nil:
            return nil
        case started: // 响应已开始（Start 帧已发给宿主）
            return sendForwardError(stream, "PLUGIN_WS_STREAM", publicError(err), true)
        case cfg.HTTPFallbackBeforeFirstEvent: // cfg 偏移 +1 的 bool
            return s.forwardHTTP(stream, start, body, cfg)   // 透明回退
        default:
            return sendForwardError(stream, "PLUGIN_WS_PREFLIGHT", publicError(err), true)
        }
    }
    return s.forwardHTTP(stream, start, body, cfg)
}
```

`sendForwardError`（内联模式，5 处实例均为此结构）：
```go
func sendForwardError(stream, code, msg string, requestSent bool) error {
    frame := &pluginv1.ForwardResponse{Frame: &pluginv1.ForwardResponse_Error{Error: &pluginv1.ForwardResponseError{
        Code: code, Message: msg, RequestSent: requestSent,
    }}}
    _ = stream.Send(frame)   // 发送失败也直接返回（返回 nil 终止流）
    return nil
}
```
错误帧构造证据：`mallocgc(0x50)` 后 `[x0+0x8]=code(string header)`、`[x0+0x18]=msg`、`[x0+0x28]=requestSent(bool)`。

ForwardRequestStart 字段偏移（实测）：Method 0x18/0x20，Url 0x28/0x30，Host 0x38/0x40，Headers map 0x48，ProxyUrl 0x50/0x58，AccountId 0x60，AccountConcurrency 0x68(int32)，Platform 0x70/0x78，AccountType 0x80/0x88，ContentLength 0x90，HasBody 0x98。

---

## 6. eligibleForWebSocket（0x1005291b0）

```go
func eligibleForWebSocket(start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config) bool {
    if !cfg.WebsocketEnabled { return false }          // cfg 偏移 0 的 bool（栈参数 sp+0x78）
    if start == nil { return false }
    if !strings.EqualFold(start.Method, "POST") { return false }   // "POST" @0x100586daf
    u, err := url.Parse(start.Url)
    if err != nil { return false }
    p := u.EscapedPath()
    if strings.HasSuffix(p, "/") { p = strings.TrimSuffix(p, "/") } // 实测：末字节'/'则去掉一位
    if len(p) < 10 || !strings.HasSuffix(p, "/responses") { return false }
    if strings.HasSuffix(p, "/responses/compact") { return false }   // 排除 compact 端点
    var m map[string]any
    if err := json.Unmarshal(body, &m); err != nil { return false }  // encoding/json/v2.Unmarshal
    var stream bool
    if err := json.Unmarshal(m["stream"], &stream); err != nil { return false } // 二次反序列化 raw 值
    return stream
}
```
后缀比较是内联 8 字节立即数比较："/respons"+"es"（0x736e_6f70_7365_722f 等），"/responses/compact" 18 字节三段比较。

---

## 7. prepareWebSocketPayload（0x100529420）

```go
func prepareWebSocketPayload(body []byte) (payload []byte, previousResponseID string, err error) {
    dec := json.NewDecoder(bytes.NewReader(body))
    var m map[string]json.RawMessage        // map 类型描述符 0x100b2ef08（值槽 24B = []byte）
    if err := dec.Decode(&m); err != nil || m == nil {
        return nil, "", errors.New("请求体必须是 JSON 对象")        // 0x10059b0df
    }
    var extra json.RawMessage
    if err := dec.Decode(&extra); !errors.Is(err, io.EOF) {
        return nil, "", errors.New("请求体包含多余 JSON 内容")      // 0x10059de17
    }
    delete(m, "background")                                          // 0x10058bddc, 10B —— Codex 专用字段
    m["type"] = json.RawMessage(`"response.create"`)                 // 17B 内联构造(0x1005907f7 的 16B + 立即数 `.create"`)
    var prev string
    _ = json.Unmarshal(m["previous_response_id"], &prev)             // 0x100592e0c, 20B；错误忽略
    payload, err = json.Marshal(m)                                   // encoding/json/v2.Marshal → 键排序输出
    return payload, strings.TrimSpace(prev), err
}
```

关键行为（均有指令级证据）：
1. **删除 `background` 字段**（Codex CLI 请求体携带，WS v2 协议不收）。
2. **注入 `"type":"response.create"`**，且值带引号 —— 以 `json.RawMessage` 直接塞原始 JSON 片段，避免转义。
3. `stream` 字段**保留**在 payload 中（只有 eligible 检查读它）。
4. 输出经 json/v2 Marshal → **map 键按字典序重排**。
5. `previous_response_id` 提取后 TrimSpace，作为返回值 → 传给 wsbridge.Acquire 做会话粘滞。

---

## 8. forwardWebSocket（0x100529770）—— 主力路径

签名（寄存器+栈参推断）：
```go
func (s *Server) forwardWebSocket(
    stream pluginv1.TransportPlugin_ForwardServer,  // x1,x2
    start *pluginv1.ForwardRequestStart,            // x3
    body []byte,                                     // x4,x5,x6
    cfg pluginconfig.Config,                         // 栈（基址 sp+0x598，0xa8 字节）
) (started bool, err error)
```

### 8.1 阶段一：准备（0x100529770-0x100529af4）
```go
payload, prevID, err := prepareWebSocketPayload(body)
if err != nil { return false, err }
wsURL, err := websocketURL(start.Url)
if err != nil { return false, err }
header := headersFromProto(start.Headers)
delete(header, "Accept")          // 0x10058811e —— WS 升级请求不带
delete(header, "Content-Type")    // 0x10058d2e1
delete(header, "Content-Length")  // 0x10058e69d
header.Set("Openai-Beta", "responses_websockets=2026-02-06")   // key 原文 "OpenAI-Beta"(0x10058c89b) 规范化；值 0x10059bf2b, 31B
for k, v := range cfg.ExtraHeaders {   // cfg+0xa0 的 map[string]string（栈 sp+0x638）
    header.Set(canonical(k), v)         // mapIter 循环 @0x1005299c8-0x100529a84
}
ctx := stream.Context()
lease, meta, err := s.wsp.Acquire(ctx, wsURL, header, start.AccountId, start.AccountConcurrency, start.Host, prevID)
if err != nil { return false, err }    // → 上层走 fallback 或 PLUGIN_WS_PREFLIGHT
```

### 8.2 阶段二：defer 清理（0x100529b08）
```go
var completedOK bool          // sp+0x76
defer func() {                // func1 @0x10052d070
    if !completedOK { lease.MarkBroken() }
}(&completedOK, lease)
```
即：任何非终态退出（含错误路径）都会把连接标记为损坏，不回池。

### 8.3 阶段三：写 + 首读（超时分离）
```go
wctx, cancelW := context.WithTimeout(ctx, time.Duration(cfg[+0x8])*time.Second)   // sp+0x5a0
err = lease.Write(wctx, payload)
cancelW()
if err != nil { return false, err }   // 未开始 → 可回退
rctx, cancelR := context.WithTimeout(ctx, time.Duration(cfg[+0x10])*time.Second)  // sp+0x5a8 = 首事件超时
data, err := lease.Read(rctx)
cancelR()
if err != nil { return false, err }
typ, id2, err := parseEvent(data)
if err != nil { return false, err }
```
cfg+0x8 / cfg+0x10 / cfg+0x18 三个连续 int64 超时字段与 UI 表单顺序 `dial_timeout_seconds / first_event_timeout_seconds / event_read_timeout_seconds` 对应 `[推测：字段名映射，偏移已确证]`。

### 8.4 阶段四：构造响应 Start（首事件到达即发）
```go
var respHeader http.Header
if meta.HandshakeHeaders != nil {          // Acquire 第二返回值 [sp,#0x180]
    respHeader = make(http.Header)
    for k, v := range meta.HandshakeHeaders { respHeader[k] = v }   // 深拷贝(值切片 typedslicecopy)
} else {
    respHeader = make(http.Header)          // 带随机种子(runtime.rand)
}
removeHopByHop(respHeader)
respHeader.Set("Content-Type", "text/event-stream")              // 0x100590808
respHeader.Set("Cache-Control", "no-cache")                      // 0x10058a4ad
respHeader.Set("X-Accel-Buffering", "no")                        // 0x100586906
respHeader.Set("X-Sub2api-Plugin-Preflight-Sse", "1")            // key 0x10059b0fd(30B)，值 "1"
respHeader.Set("X-Sub2api-Upstream-Transport", "websocket-v2")   // key 0x1005992b4(28B)，值 0x10058d2ed
protoHeaders := headersToProto(respHeader)
if err := stream.Send(&pluginv1.ForwardResponse{Frame: Start{
    StatusCode: 200, Status: "200 OK",           // 0x100588124
    Protocol: "HTTP/1.1", ProtocolMajor: 1, ProtocolMinor: 1,
    Headers: protoHeaders, ContentLength: -1,    // chunked 语义
}}); err != nil { return false, err }            // started=false（宿主没收到）
```
**`X-Sub2api-Plugin-Preflight-Sse: 1` 是插件发给宿主的信号：本响应体是插件合成的 SSE 流**（宿主据此走透传/统计路径）`[语义为推测，头部存在已确证]`。

### 8.5 阶段五：事件循环
```go
streamStart := time.Now()
var total int64
var lastID string
first := true
for {
    if err := sendSSEEvent(stream, data, &total); err != nil { return true, err }
    // 终态判定（内联 isTerminal，逐字节比较）：
    //   len==13: "response.done"
    //   len==15: "response.failed"
    //   len==17: "response.canceled"    （单 l 拼写！）
    //   len==18: "response.cancelled" 或 "response.completed"
    //   len==19: "response.incomplete"
    if isTerminal(strings.TrimSpace(typ)) {
        completedOK = true
        if terminalReusable(typ) {   // 仅 "response.completed" / "response.done"
            lease.Release(strings.TrimSpace(id2))   // 或循环累计的 id —— 见下
        } else {
            lease.MarkBroken()       // failed/canceled/incomplete → 连接弃用
        }
        err := sendEnd(stream, total, streamStart)
        return true, err
    }
    // 后续读：EventReadTimeout
    if cfg.EventReadTimeout > 0 { rctx = WithTimeout(ctx, it) } else { rctx = ctx }  // sp+0x5b0
    data, err = lease.Read(rctx)
    if err != nil { return true, err }
    typ, id2, err = parseEvent(data)
    if err != nil { return true, err }
    lastID += … // [推测：跨事件累计第二返回值，编译样式的字符串拼接零跳过模式]
}
```
注意首事件也走同一 isTerminal/terminalReusable 判定（第一段代码与循环体重复出现同一组比较）。
错误路径 started 标志：响应 Start 发送成功后的一切失败 → `started=true`（对应 `PLUGIN_WS_STREAM`）。

`Release(x1, x2)` 第二参数：首事件路径传 parseEvent 的第二返回值（[sp,#0x1a0]/[sp,#0xd0]），循环路径传累计值（[sp,#0x150]/[sp,#0x90]）`[语义待 wsbridge 分析确认——大概率是 response_id，用于把会话粘到该连接]`。

### 8.6 isTerminal / terminalReusable（内联，字节级证据）
```
isTerminal(type) ∈ {
  "response.done"(13), "response.failed"(15), "response.canceled"(17),
  "response.cancelled"(18), "response.completed"(18), "response.incomplete"(19)
}
terminalReusable(type) ∈ { "response.completed", "response.done" }
```

---

## 9. forwardHTTP（0x10052ab20）

```go
func (s *Server) forwardHTTP(stream, start, body, cfg) error {
    ctx := stream.Context()
    req, err := buildHTTPRequest(ctx, start, body, cfg)
    if err != nil { return sendForwardError(stream, "PLUGIN_PROXY", publicError(err), false) }
    client, _, _, err := s.tp.Acquire(start.AccountId, start.AccountConcurrency)  // 多返回值，err 在 x4/x5
    if err != nil { return sendForwardError(stream, "PLUGIN_PROXY", publicError(err), false) }
    defer <清理>[推测: transport 层释放闭包]        // deferprocStack @0x10052ad18
    reqStart := time.Now()
    resp, err := client.Do(req)                    // net/http.(*Client).do
    if err != nil {
        return sendForwardError(stream, "PLUGIN_UPSTREAM_TRANSPORT", publicError(err), true) // 0x100596ad5, 25B
    }
    if resp == nil {
        return sendForwardError(stream, "PLUGIN_EMPTY_RESPONSE", "上游未返回响应", true)      // 0x1005939db/0x1005939f0
    }
    defer resp.Body.Close()                        // deferwrap1 @0x10052d0b0（捕获 resp.Body 接口）
    if err := stream.Send(responseStart(resp)); err != nil { return err }
    var total int64
    buf := make([]byte, 32768)                     // 0x8000
    for {
        n, err := resp.Body.Read(buf)
        if n > 0 {
            chunk := append([]byte(nil), buf[:n]...)  // growslice+memmove 拷贝
            if err := stream.Send(&ForwardResponse{Frame: BodyChunk(chunk)}); err != nil { return err }
            total += int64(n)
        }
        if err != nil {
            if errors.Is(err, io.EOF) { break }
            return sendForwardError(stream, "PLUGIN_RESPONSE_READ", publicError(err), true)  // 0x100592e20
        }
    }
    return sendEnd(stream, total, reqStart)
}
```

---

## 10. 辅助函数

### buildHTTPRequest（0x10052b460）
```go
func buildHTTPRequest(ctx, start, body, cfg) (*http.Request, error) {
    if start == nil || start.Method == "" || start.Url == "" {
        return nil, errors.New("请求方法和 URL 不能为空")             // 0x10059cd94
    }
    u, err := url.Parse(start.Url)
    if err != nil { return nil, errors.New("请求 URL 无效") }        // 0x10059082a（5汉字+空格+URL=17B）
    if _, err := url.SplitHostPort(u.Host); err == nil {
        return nil, errors.New("请求 URL 无效")                       // 显式 host:port 被拒绝
    }
    if u.Scheme != "http" && u.Scheme != "https" { …同上错误 }
    var reader io.Reader
    if start.HasBody {
        if start.ContentLength >= 0 && start.ContentLength != int64(len(body)) {
            return nil, errors.New("请求体长度与 Content-Length 不一致") // 0x1005a665c, 43B
        }
        reader = bytes.NewReader(body)      // 0x28 字节 bytes.Reader
    }
    req, err := http.NewRequestWithContext(ctx, start.Method, u.String(), reader)
    if err != nil { return nil, err }
    req.ContentLength = start.ContentLength
    req.Host = strings.TrimSpace(start.Host)
    if req.Host == "" { req.Host = u.Host }
    req.Header = headersFromProto(start.Headers)
    delete(req.Header, "Host")
    for k, v := range cfg.ExtraHeaders { req.Header.Set(canonical(k), v) }   // cfg+0xa0
    if _, err := cfg.ResolveProxy(start.ProxyUrl); err != nil { return nil, err }  // 仅校验；代理实际在 transport 层生效[推测]
    return req, nil
}
```
`scheme 比较`：4 字节 "http"(0x70747468)、5 字节 "https"，内联。

### websocketURL（0x10052b9f0）
```go
func websocketURL(rawurl string) (string, error) {
    u, err := url.Parse(rawurl)
    if err != nil { return "", errors.New("请求 URL 无效") }
    switch u.Scheme {
    case "http":  u.Scheme = "ws"    // 0x100586908
    case "https": u.Scheme = "wss"   // 0x100586ad0
    default: return "", fmt.Errorf("不支持的 WebSocket URL 协议 %q", u.Scheme)  // 0x1005a0782
    }
    return u.String(), nil
}
```

### parseEvent（0x10052bc30）
```go
// 反序列化目标为 0x20 字节结构体（类型描述符 @0x100b87500）：
//   +0x00 Type string                         json:"type"
//   +0x10 Response struct{ ID string json:"id" } json:"response"
// 调用 encoding/json/v2.Unmarshal(data, &ev, &jsonopts.DefaultOptionsV1)
// ——即源码中被内联的 v1 json.Unmarshal。
func parseEvent(data []byte) (typ string, id string, err error) {
    var ev struct {
        Type     string `json:"type"`
        Response struct{ ID string `json:"id"` } `json:"response"`
    }
    if err := json.Unmarshal(data, &ev); err != nil {
        return "", "", errors.New("上游 WebSocket 事件不是有效 JSON")   // 0x1005a3fc2
    }
    ev.Type = strings.TrimSpace(ev.Type)
    if ev.Type == "" {
        return "", "", errors.New("上游 WebSocket 事件缺少 type")      // 0x10059ee36
    }
    return ev.Type, strings.TrimSpace(ev.Response.ID), nil   // ldp [x2,#0x10] = ev.Response.ID
}
```
> v0.3.4 更正：此前把第二字段记为顶层 `string`，还原代码因此在真实事件
> （`response` 为对象）上必然解码失败。经 Mach-O 类型元数据解析确证为嵌套结构体。

### sendSSEEvent（0x10052bdd0）
```go
func sendSSEEvent(stream, data []byte, total *int64) error {
    buf := make([]byte, 0, 6+len(data))   // makeslice
    buf = append(buf, "data: "...)        // 'd','a','t','a' (0x61746164) + ": "(0x203a) 内联立即数
    buf = append(buf, data...)
    buf = append(buf, '\n', '\n')         // 0x0a0a
    if err := stream.Send(&ForwardResponse{Frame: BodyChunk(buf)}); err != nil { return err }
    *total += int64(len(buf))             // 计数含 "data: " 前缀与空行
    return nil
}
```
**没有 `event:` 行** —— 仅 `data:` 帧；事件名靠 JSON 里的 `type` 字段传达给宿主。

### sendEnd（0x10052bfb0）
```go
func sendEnd(stream, bytesReceived int64, start time.Time) error {
    return stream.Send(&ForwardResponse{Frame: End{&ForwardResponseEnd{
        BytesReceived: bytesReceived,
        DurationMs:    time.Since(start).Milliseconds(),   // 魔数除法 /1e6
    }}})  // 发送错误原样返回
}
```

### receiveRequestBody（0x10052c0f0）
```go
func receiveRequestBody(stream, expectBody bool, maxBytes int64) ([]byte, error) {
    var buf bytes.Buffer
    for {
        req, err := stream.Recv()
        if err != nil {
            if errors.Is(err, io.EOF) { return buf.Bytes(), nil }   // 容忍缺 body_end
            return nil, err
        }
        switch f := req.Frame.(type) {
        case *ForwardRequest_BodyChunk:      // 0x100c76aa0
            if len(f.BodyChunk) > 0 {
                if !expectBody { return nil, errors.New("无请求体时收到 body_chunk") }   // 0x10059cdb4
                if int64(buf.Len())+int64(len(f.BodyChunk)) > maxBytes {
                    return nil, errors.New("请求体超过插件配置上限")                      // 0x10059de38
                }
                buf.Write(f.BodyChunk)
            }
        case *ForwardRequest_BodyEnd:        // 0x100c76a80
            if f.BodyEnd { return buf.Bytes(), nil }
        case *ForwardRequest_Start:           // 0x100c76ac0
            return nil, errors.New("重复请求元数据")                                     // 0x100593a05
        }
    }
}
```

### responseStart（0x10052c3d0）
```go
func responseStart(resp *http.Response) *pluginv1.ForwardResponseStart {
    return &ForwardResponseStart{
        StatusCode: resp.StatusCode, Status: resp.Status,
        Protocol: resp.Proto, ProtocolMajor: resp.ProtoMajor, ProtocolMinor: resp.ProtoMinor,
        Headers: headersToProto(resp.Header), ContentLength: resp.ContentLength,
    }
}
```

### headersFromProto（0x10052c4b0）/ headersToProto（0x10052c8d0）
```go
func headersFromProto(in map[string]*pluginv1.HeaderValues) http.Header {
    out := make(http.Header)
    for k, hv := range in {
        key := textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))
        if key == "" || isHopByHopHeader(key) { continue }
        for _, v := range hv.Values {
            if strings.IndexAny(v, "\r\n") >= 0 { continue }   // CRLF 注入防护！
            out[key] = append(out[key], v)
        }
    }
    return out
}
// headersToProto 镜像：http.Header → proto map，同样跳过 hop-by-hop 与空键
```

### removeHopByHop（0x10052cca0）
```go
func removeHopByHop(h http.Header) {
    for k := range h {
        ck := textproto.CanonicalMIMEHeaderKey(k)
        if isHopByHopHeader(ck) { delete(h, ck) }
    }
}
```

### isHopByHopHeader（内联，8 个头，字节级确证）
```go
func isHopByHopHeader(name string) bool {
    switch name {
    case "TE"(2), "Trailer"(7), "Upgrade"(7), "Connection"(10), "Keep-Alive"(10),
         "Transfer-Encoding"(17), "Proxy-Authenticate"(18), "Proxy-Authorization"(19):
        return true
    }
    return false
}
```

### publicError（0x10052cf70）
```go
func publicError(err error) string {
    if err == nil { return "" }
    s := strings.TrimSpace(err.Error())
    if len(s) > 512 { s = s[:512] }
    return s
}
```

---

## 11. 头部处理规则汇总表

### 出站（→上游）
| 处理 | 适用路径 | 证据 |
|---|---|---|
| TrimSpace + Canonical 化键 | 所有 | headersFromProto |
| 丢弃 8 个 hop-by-hop 头 | 所有 | isHopByHopHeader |
| 丢弃含 `\r`/`\n` 的值 | 所有 | IndexAny 防注入 |
| 删 `Accept` / `Content-Type` / `Content-Length` | WS | mapdelete ×3 |
| 设 `Openai-Beta: responses_websockets=2026-02-06` | WS | mapassign |
| 套用 cfg.ExtraHeaders（cfg+0xa0 map[string]string） | WS + HTTP | 两处 mapIter 循环 |
| 删 `Host` | HTTP（构造后） | mapdelete |

### 入站（→宿主）
| 处理 | 适用路径 |
|---|---|
| 响应头 = WS 握手响应头深拷贝（或空表）→ 去 hop-by-hop | WS |
| 追加 `Content-Type: text/event-stream`、`Cache-Control: no-cache`、`X-Accel-Buffering: no`、`X-Sub2api-Plugin-Preflight-Sse: 1`、`X-Sub2api-Upstream-Transport: websocket-v2` | WS |
| 原样转 proto（含 hop-by-hop 过滤、空键跳过） | HTTP + WS |

---

## 12. 错误码总表

| Code | Message | RequestSent | 触发点 |
|---|---|---|---|
| PLUGIN_NOT_READY | 传输组件未初始化 | false | Server/池为 nil |
| PLUGIN_INVALID_REQUEST | 缺少请求元数据 | false | 首帧 Recv 得 io.EOF |
| PLUGIN_INVALID_REQUEST | 第一帧必须是请求元数据 | false | 首帧非 Start |
| PLUGIN_INVALID_REQUEST | （POST/URL/长度类校验消息） | false | buildHTTPRequest |
| PLUGIN_SCOPE_MISMATCH | 插件仅处理 OpenAI OAuth 账号 | false | platform/account_type 不符 |
| PLUGIN_REQUEST_BODY | publicError | false | receiveRequestBody 失败 |
| PLUGIN_PROXY | publicError | false | buildHTTPRequest/tp.Acquire 失败 |
| PLUGIN_UPSTREAM_TRANSPORT | publicError | true | client.Do 失败 |
| PLUGIN_EMPTY_RESPONSE | 上游未返回响应 | true | resp == nil |
| PLUGIN_RESPONSE_READ | publicError | true | HTTP body 读失败 |
| PLUGIN_WS_PREFLIGHT | publicError | true | WS 失败且 !started 且未开回退 |
| PLUGIN_WS_STREAM | publicError | true | WS 失败且 started |

中文错误消息一览（rodata 精确字节）：
请求方法和 URL 不能为空 / 请求 URL 无效 / 不支持的 WebSocket URL 协议 %q / 第一帧必须是请求元数据 / 缺少请求元数据 / 重复请求元数据 / 插件仅处理 OpenAI OAuth 账号 / 请求体必须是 JSON 对象 / 请求体包含多余 JSON 内容 / 请求体超过插件配置上限 / 无请求体时收到 body_chunk / 请求体长度与 Content-Length 不一致 / 上游未返回响应 / 上游 WebSocket 事件缺少 type / 上游 WebSocket 事件不是有效 JSON / 传输组件未初始化 / 配置已原子应用 / OpenAI OAuth WS→SSE 加速器就绪

---

## 13. cfg 偏移速查（供 pluginconfig 包交叉验证）

| 偏移 | 用途（观测点） |
|---|---|
| +0x00 | bool WebsocketEnabled（eligibleForWebSocket 栈参） |
| +0x01 | bool HTTPFallbackBeforeFirstEvent（Forward 回退判定） |
| +0x08 | int64 超时#1 —— lease.Write 截止 [推测=dial_timeout_seconds] |
| +0x10 | int64 超时#2 —— 首事件 Read 截止 [推测=first_event_timeout_seconds] |
| +0x18 | int64 超时#3 —— 循环 Read 截止（≤0 不限时）[推测=event_read_timeout_seconds] |
| +0x38 | int64 MaxRequestBodyBytes（receiveRequestBody 上限） |
| +0xa0 | map[string]string ExtraHeaders（HTTP+WS 出站统一附加） |
| 总大小 | 0xa8（21 字） |

---

## 14. 待确认项（交给 wsbridge / pluginconfig 分析）

1. ~~parseEvent 第二字段的 JSON tag~~ —— 已解决（v0.3.4）：类型描述符 0x100b87500 为 `Response struct{ID string "json:\"id\""} "json:\"response\""`，即 response.id，见 §parseEvent。
2. `lease.Release(x1, x2)` 的第二参数语义（粘滞 ID 注册 vs 统计）。
3. wsbridge.Pool.Acquire 的完整参数（host、prevID 如何参与 connectionKey/stickyKey）。
4. transport.Pool.Acquire 多返回值中 x1 的用途（释放句柄？）。
5. forwardHTTP 首个 defer 的确切闭包。
