// Package pluginserver 实现 pluginv1.TransportPlugin gRPC 契约：
// 把宿主的出站 HTTP 请求流转换为上游 WebSocket（OpenAI OAuth 流式
// Responses 专用），并把 WS 事件回流为 SSE 帧发给宿主。
//
// 逆向还原说明（darwin-arm64，函数区间 0x100527c90-0x10052d120）：
//   - Forward 状态机、错误码表、头部处理规则均有指令级证据；
//   - Server 结构体 0xd0 字节：RWMutex + Config + 两个池指针，
//     另嵌入空的 UnimplementedTransportPluginServer（testEmbeddedByValue
//     包装方法证明按值嵌入）；
//   - isTerminal 六种终态（含 canceled 单/双 l 两种拼写）为内联比较，
//     仅 completed/done 允许连接回池复用。
// 证据见 docs/pluginserver-analysis.md。
package pluginserver

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/textproto"
	"net/url"
	"strings"
	"sync"
	"time"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
)

// 插件静态元数据（GetInfo，rodata 常量）。
const (
	pluginID      = "local.sub2api.openai-ws-sse-accelerator"
	pluginVersion = "0.3.1"
	capability    = "openai.oauth.outbound_transport.v1"
)

// OpenAI Responses-over-WebSocket 的 beta 开关头（值 31B @0x10059bf2b）。
// 这是整个插件的先决条件：上游 WS 端点仍在 beta 灰度。
const websocketsBeta = "responses_websockets=2026-02-06"

// Server 实现 TransportPluginServer。
type Server struct {
	pluginv1.UnimplementedTransportPluginServer // 仅提供 InitHostServices 的 Unimplemented（本插件不用宿主服务）

	mu  sync.RWMutex          // +0x00
	cfg pluginconfig.Config   // +0x18（ApplyConfig 写锁下整体替换）
	tp  *transport.Pool       // +0xc0 出站 HTTP 传输池
	wsp *wsbridge.Pool        // +0xc8 WebSocket 连接池
}

// New 用默认配置构造 Server。
func New() *Server {
	cfg := pluginconfig.Default()
	tp := transport.New(cfg)
	wsp := wsbridge.New(cfg, tp)
	return &Server{cfg: cfg, tp: tp, wsp: wsp}
}

// config 读取配置快照（@0x100529070）。
func (s *Server) config() pluginconfig.Config {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cfg
}

// ---------- gRPC 配置面 ----------

// GetInfo（@0x100527f20）。
func (s *Server) GetInfo(context.Context, *pluginv1.GetInfoRequest) (*pluginv1.GetInfoResponse, error) {
	return &pluginv1.GetInfoResponse{
		PluginId:            pluginID,
		PluginVersion:       pluginVersion,
		ProtocolVersion:     1,
		TransportApiVersion: 1,
		Capabilities:        []string{capability},
	}, nil
}

// Health（@0x100527fe0）：两个池就绪即健康。
func (s *Server) Health(context.Context, *pluginv1.HealthRequest) (*pluginv1.HealthResponse, error) {
	healthy := s.tp != nil && s.wsp != nil
	msg := "OpenAI OAuth WS→SSE 加速器就绪"
	if !healthy {
		msg = "传输组件未初始化"
	}
	return &pluginv1.HealthResponse{Healthy: healthy, Message: msg}, nil
}

// ValidateConfig（@0x1005280a0）。
func (s *Server) ValidateConfig(ctx context.Context, req *pluginv1.ValidateConfigRequest) (*pluginv1.ValidateConfigResponse, error) {
	_, normalized, err := pluginconfig.Parse(req.GetConfigJson())
	if err != nil {
		return &pluginv1.ValidateConfigResponse{Valid: false, Message: publicError(err)}, nil
	}
	return &pluginv1.ValidateConfigResponse{Valid: true, NormalizedConfigJson: normalized}, nil
}

// ApplyConfig（@0x1005281d0）：写锁下原子替换配置并同步两个池。
func (s *Server) ApplyConfig(ctx context.Context, req *pluginv1.ApplyConfigRequest) (*pluginv1.ApplyConfigResponse, error) {
	cfg, _, err := pluginconfig.Parse(req.GetConfigJson())
	if err != nil {
		return &pluginv1.ApplyConfigResponse{Message: publicError(err)}, nil
	}
	s.mu.Lock()
	s.cfg = cfg
	s.tp.Apply(cfg)
	s.wsp.Apply(cfg)
	s.mu.Unlock()
	return &pluginv1.ApplyConfigResponse{Applied: true, Message: "配置已原子应用"}, nil
}

// TestConfig（@0x100528480）：用临时池 Probe 一次，报告延迟。
func (s *Server) TestConfig(ctx context.Context, req *pluginv1.TestConfigRequest) (*pluginv1.TestConfigResponse, error) {
	cfg, _, err := pluginconfig.Parse(req.GetConfigJson())
	if err != nil {
		return &pluginv1.TestConfigResponse{Success: false, Message: publicError(err)}, nil
	}
	pool := transport.New(cfg)
	start := time.Now()
	if err := pool.Probe(ctx, cfg); err != nil {
		return &pluginv1.TestConfigResponse{
			Success: false, Message: publicError(err), LatencyMs: time.Since(start).Milliseconds(),
		}, nil
	}
	return &pluginv1.TestConfigResponse{Success: true, LatencyMs: time.Since(start).Milliseconds()}, nil
}

// ---------- Forward 主状态机（@0x100528740） ----------

func (s *Server) Forward(stream pluginv1.TransportPlugin_ForwardServer) error {
	if s == nil || s.tp == nil || s.wsp == nil {
		return sendForwardError(stream, "PLUGIN_NOT_READY", "传输组件未初始化", false)
	}
	req, err := stream.Recv()
	if err != nil {
		if errors.Is(err, io.EOF) {
			return sendForwardError(stream, "PLUGIN_INVALID_REQUEST", "缺少请求元数据", false)
		}
		return err
	}
	start := req.GetStart()
	if start == nil {
		return sendForwardError(stream, "PLUGIN_INVALID_REQUEST", "第一帧必须是请求元数据", false)
	}
	if start.GetPlatform() != "openai" || start.GetAccountType() != "oauth" {
		return sendForwardError(stream, "PLUGIN_SCOPE_MISMATCH", "插件仅处理 OpenAI OAuth 账号", false)
	}
	cfg := s.config()
	body, err := receiveRequestBody(stream, start.GetHasBody(), cfg.MaxRequestBodyBytes)
	if err != nil {
		return sendForwardError(stream, "PLUGIN_REQUEST_BODY", publicError(err), false)
	}
	if eligibleForWebSocket(start, body, cfg) {
		started, err := s.forwardWebSocket(stream, start, body, cfg)
		switch {
		case err == nil:
			return nil
		case started:
			// 响应已开始（Start 帧已发出），无法回退
			return sendForwardError(stream, "PLUGIN_WS_STREAM", publicError(err), true)
		case cfg.HTTPFallbackBeforeFirstEvent:
			return s.forwardHTTP(stream, start, body, cfg) // 首事件前失败 → 透明回退 HTTP
		default:
			return sendForwardError(stream, "PLUGIN_WS_PREFLIGHT", publicError(err), true)
		}
	}
	return s.forwardHTTP(stream, start, body, cfg)
}

// sendForwardError 发送错误帧并正常结束流（发送失败也返回 nil 终止）。
func sendForwardError(stream pluginv1.TransportPlugin_ForwardServer, code, msg string, requestSent bool) error {
	_ = stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_Error{Error: &pluginv1.ForwardResponseError{
			Code: code, Message: msg, RequestSent: requestSent,
		}},
	})
	return nil
}

// eligibleForWebSocket（@0x1005291b0）：POST + /responses（排除 compact）
// + body JSON "stream":true + 配置开关。v0.3.0 扩展：allowlist 模式下
// 仅名单内账号走 WS，其余账号由 forwardHTTP 直转（ADR-0001）。
func eligibleForWebSocket(start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config) bool {
	if !cfg.WebSocketEnabled {
		return false
	}
	if start == nil {
		return false
	}
	if !cfg.WSAccountAllowed(start.GetAccountId()) {
		return false
	}
	if !strings.EqualFold(start.GetMethod(), "POST") {
		return false
	}
	u, err := url.Parse(start.GetUrl())
	if err != nil {
		return false
	}
	p := u.EscapedPath()
	p = strings.TrimSuffix(p, "/")
	if !strings.HasSuffix(p, "/responses") {
		return false
	}
	if strings.HasSuffix(p, "/responses/compact") {
		return false
	}
	var m map[string]json.RawMessage
	if err := json.Unmarshal(body, &m); err != nil {
		return false
	}
	var stream bool
	if err := json.Unmarshal(m["stream"], &stream); err != nil {
		return false
	}
	return stream
}

// prepareWebSocketPayload（@0x100529420）：请求体 JSON 改写为 WS v2 的
// response.create 消息。
//
//   - 删除 "background" 字段（Codex CLI 专用，WS 协议不接受）；
//   - 以 RawMessage 注入 "type":"response.create"；
//   - 提取 previous_response_id（TrimSpace）供会话粘性；
//   - 经 json Marshal 重排键序输出。
func prepareWebSocketPayload(body []byte) (payload []byte, previousResponseID string, err error) {
	dec := json.NewDecoder(bytes.NewReader(body))
	var m map[string]json.RawMessage
	if err := dec.Decode(&m); err != nil || m == nil {
		return nil, "", errors.New("请求体必须是 JSON 对象")
	}
	var extra json.RawMessage
	if err := dec.Decode(&extra); !errors.Is(err, io.EOF) {
		return nil, "", errors.New("请求体包含多余 JSON 内容")
	}
	delete(m, "background")
	m["type"] = json.RawMessage(`"response.create"`)
	var prev string
	_ = json.Unmarshal(m["previous_response_id"], &prev)
	payload, err = json.Marshal(m)
	return payload, strings.TrimSpace(prev), err
}

// forwardWebSocket（@0x100529770）—— 主力路径。
// 返回 started 表示响应 Start 帧是否已发给宿主（决定能否回退 HTTP）。
func (s *Server) forwardWebSocket(
	stream pluginv1.TransportPlugin_ForwardServer,
	start *pluginv1.ForwardRequestStart,
	body []byte,
	cfg pluginconfig.Config,
) (started bool, err error) {

	payload, prevID, err := prepareWebSocketPayload(body)
	if err != nil {
		return false, err
	}
	wsURL, err := websocketURL(start.GetUrl())
	if err != nil {
		return false, err
	}
	header := headersFromProto(start.GetHeaders())
	// WS 升级请求语义与 HTTP 不同，删掉这三个头
	delete(header, "Accept")
	delete(header, "Content-Type")
	delete(header, "Content-Length")
	header.Set("Openai-Beta", websocketsBeta)
	for k, v := range cfg.ExtraHeaders {
		header.Set(k, v)
	}

	ctx := stream.Context()
	lease, handshake, err := s.wsp.Acquire(ctx, wsURL, header,
		start.GetAccountId(), start.GetAccountConcurrency(), start.GetProxyUrl(), prevID)
	if err != nil {
		return false, err
	}

	// 任何非终态退出（含 panic 安全路径外的错误）都把连接标记为损坏。
	var completedOK bool
	defer func() {
		if !completedOK {
			lease.MarkBroken()
		}
	}()

	// ---- 写请求（dial 超时约束写阶段）----
	wctx, cancelW := context.WithTimeout(ctx, time.Duration(cfg.DialTimeoutSeconds)*time.Second)
	err = lease.Write(wctx, payload)
	cancelW()
	if err != nil {
		return false, err
	}

	// ---- 首读（first_event_timeout_seconds 约束）----
	rctx, cancelR := context.WithTimeout(ctx, time.Duration(cfg.FirstEventTimeoutSeconds)*time.Second)
	data, err := lease.Read(rctx)
	cancelR()
	if err != nil {
		return false, err
	}
	typ, respID, err := parseEvent(data)
	if err != nil {
		return false, err
	}

	// ---- 构造合成 SSE 响应头并发 Start 帧 ----
	respHeader := make(http.Header)
	for k, vv := range handshake {
		respHeader[k] = append([]string(nil), vv...)
	}
	removeHopByHop(respHeader)
	respHeader.Set("Content-Type", "text/event-stream")
	respHeader.Set("Cache-Control", "no-cache")
	respHeader.Set("X-Accel-Buffering", "no")
	respHeader.Set("X-Sub2api-Plugin-Preflight-Sse", "1")              // 告知宿主：本响应体是插件合成的 SSE
	respHeader.Set("X-Sub2api-Upstream-Transport", "websocket-v2")     // 观测标记：实际走了 WS v2
	if err := stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_Start{Start: &pluginv1.ForwardResponseStart{
			StatusCode: 200, Status: "200 OK",
			Protocol: "HTTP/1.1", ProtocolMajor: 1, ProtocolMinor: 1,
			Headers: headersToProto(respHeader), ContentLength: -1,
		}},
	}); err != nil {
		return false, err
	}
	started = true

	// ---- 事件循环 ----
	streamStart := time.Now()
	var total int64
	lastID := respID
	for {
		if err := sendSSEEvent(stream, data, &total); err != nil {
			return true, err
		}
		if isTerminal(typ) {
			completedOK = true
			if terminalReusable(typ) {
				lease.Release(strings.TrimSpace(lastID))
			} else {
				lease.MarkBroken()
			}
			return true, sendEnd(stream, total, streamStart)
		}
		if cfg.EventReadTimeoutSeconds > 0 {
			rctx, cancelR = context.WithTimeout(ctx, time.Duration(cfg.EventReadTimeoutSeconds)*time.Second)
		} else {
			rctx, cancelR = ctx, func() {}
		}
		data, err = lease.Read(rctx)
		cancelR()
		if err != nil {
			return true, err
		}
		typ, respID, err = parseEvent(data)
		if err != nil {
			return true, err
		}
		if id := strings.TrimSpace(respID); id != "" {
			lastID = id
		}
	}
}

// isTerminal：六种终态事件（含 canceled 的两种拼写——上游历史遗留）。
func isTerminal(typ string) bool {
	switch typ {
	case "response.done", "response.failed", "response.canceled",
		"response.cancelled", "response.completed", "response.incomplete":
		return true
	}
	return false
}

// terminalReusable：终态后连接是否可回池（正常完成才复用）。
func terminalReusable(typ string) bool {
	return typ == "response.completed" || typ == "response.done"
}

// forwardHTTP（@0x10052ab20）：HTTP 直传（非流式请求 + WS 回退路径）。
func (s *Server) forwardHTTP(
	stream pluginv1.TransportPlugin_ForwardServer,
	start *pluginv1.ForwardRequestStart,
	body []byte,
	cfg pluginconfig.Config,
) error {
	ctx := stream.Context()
	req, err := buildHTTPRequest(ctx, start, body, cfg)
	if err != nil {
		return sendForwardError(stream, "PLUGIN_PROXY", publicError(err), false)
	}
	client, release, _, err := s.tp.Acquire(start.GetAccountId(), start.GetAccountConcurrency(), start.GetProxyUrl())
	if err != nil {
		return sendForwardError(stream, "PLUGIN_PROXY", publicError(err), false)
	}
	defer release()

	reqStart := time.Now()
	resp, err := client.Do(req)
	if err != nil {
		return sendForwardError(stream, "PLUGIN_UPSTREAM_TRANSPORT", publicError(err), true)
	}
	if resp == nil {
		return sendForwardError(stream, "PLUGIN_EMPTY_RESPONSE", "上游未返回响应", true)
	}
	defer resp.Body.Close()
	if err := stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_Start{Start: responseStart(resp)},
	}); err != nil {
		return err
	}
	var total int64
	buf := make([]byte, 32768)
	for {
		n, err := resp.Body.Read(buf)
		if n > 0 {
			chunk := append([]byte(nil), buf[:n]...)
			if err := stream.Send(&pluginv1.ForwardResponse{
				Frame: &pluginv1.ForwardResponse_BodyChunk{BodyChunk: chunk},
			}); err != nil {
				return err
			}
			total += int64(n)
		}
		if err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			return sendForwardError(stream, "PLUGIN_RESPONSE_READ", publicError(err), true)
		}
	}
	return sendEnd(stream, total, reqStart)
}

// ---------- 辅助函数 ----------

// buildHTTPRequest（@0x10052b460）：proto Start 帧 → http.Request。
func buildHTTPRequest(ctx context.Context, start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config) (*http.Request, error) {
	if start == nil || start.GetMethod() == "" || start.GetUrl() == "" {
		return nil, errors.New("请求方法和 URL 不能为空")
	}
	u, err := url.Parse(start.GetUrl())
	if err != nil {
		return nil, errors.New("请求 URL 无效")
	}
	if _, _, err := net_SplitHostPort(u.Host); err == nil {
		return nil, errors.New("请求 URL 无效") // 显式 host:port 被拒绝（端口由代理/传输层决定）
	}
	if u.Scheme != "http" && u.Scheme != "https" {
		return nil, errors.New("请求 URL 无效")
	}
	var reader io.Reader
	if start.GetHasBody() {
		if cl := start.GetContentLength(); cl >= 0 && cl != int64(len(body)) {
			return nil, errors.New("请求体长度与 Content-Length 不一致")
		}
		reader = bytes.NewReader(body)
	}
	req, err := http.NewRequestWithContext(ctx, start.GetMethod(), u.String(), reader)
	if err != nil {
		return nil, err
	}
	req.ContentLength = start.GetContentLength()
	req.Host = strings.TrimSpace(start.GetHost())
	if req.Host == "" {
		req.Host = u.Host
	}
	req.Header = headersFromProto(start.GetHeaders())
	delete(req.Header, "Host")
	for k, v := range cfg.ExtraHeaders {
		req.Header.Set(k, v)
	}
	// 代理地址预校验（与原版一致：account 模式下坏账号代理在此提前报错；
	// 实际代理生效在 transport 层）。
	if _, _, err := cfg.ResolveProxy(start.GetProxyUrl()); err != nil {
		return nil, err
	}
	return req, nil
}

// net_SplitHostPort 判断 host 是否带显式端口（等价 net.SplitHostPort 的
// 成败语义即可）。
func net_SplitHostPort(host string) (string, string, error) {
	if i := strings.LastIndexByte(host, ':'); i >= 0 {
		return host[:i], host[i+1:], nil
	}
	return "", "", errors.New("missing port")
}

// websocketURL（@0x10052b9f0）：http→ws / https→wss，其余不变。
func websocketURL(rawurl string) (string, error) {
	u, err := url.Parse(rawurl)
	if err != nil {
		return "", errors.New("请求 URL 无效")
	}
	switch u.Scheme {
	case "http":
		u.Scheme = "ws"
	case "https":
		u.Scheme = "wss"
	default:
		return "", fmt.Errorf("不支持的 WebSocket URL 协议 %q", u.Scheme)
	}
	return u.String(), nil
}

// parseEvent（@0x10052bc30）：WS 消息 → (事件类型, response ID)。
// 第二字段 tag 经类型元数据确证为 json:"response"（顶层 response 字符串，
// 即 response ID，用于连接粘性注册）。
func parseEvent(data []byte) (typ string, responseID string, err error) {
	var ev struct {
		Type     string `json:"type"`
		Response string `json:"response"`
	}
	if err := json.Unmarshal(data, &ev); err != nil {
		return "", "", errors.New("上游 WebSocket 事件不是有效 JSON")
	}
	typ = strings.TrimSpace(ev.Type)
	if typ == "" {
		return "", "", errors.New("上游 WebSocket 事件缺少 type")
	}
	return typ, strings.TrimSpace(ev.Response), nil
}

// sendSSEEvent（@0x10052bdd0）：把上游事件原样包成 `data: <json>\n\n` 帧。
// 注意没有 event: 行——事件名靠 JSON 的 type 字段传达。
func sendSSEEvent(stream pluginv1.TransportPlugin_ForwardServer, data []byte, total *int64) error {
	buf := make([]byte, 0, 6+len(data))
	buf = append(buf, "data: "...)
	buf = append(buf, data...)
	buf = append(buf, '\n', '\n')
	if err := stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_BodyChunk{BodyChunk: buf},
	}); err != nil {
		return err
	}
	*total += int64(len(buf))
	return nil
}

// sendEnd（@0x10052bfb0）。
func sendEnd(stream pluginv1.TransportPlugin_ForwardServer, bytesReceived int64, start time.Time) error {
	return stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_End{End: &pluginv1.ForwardResponseEnd{
			BytesReceived: bytesReceived,
			DurationMs:    time.Since(start).Milliseconds(),
		}},
	})
}

// receiveRequestBody（@0x10052c0f0）：流式收完请求体， enforcing 大小上限。
func receiveRequestBody(stream pluginv1.TransportPlugin_ForwardServer, expectBody bool, maxBytes int64) ([]byte, error) {
	var buf bytes.Buffer
	for {
		req, err := stream.Recv()
		if err != nil {
			if errors.Is(err, io.EOF) {
				return buf.Bytes(), nil // 容忍缺失 body_end
			}
			return nil, err
		}
		switch f := req.GetFrame().(type) {
		case *pluginv1.ForwardRequest_BodyChunk:
			if len(f.BodyChunk) > 0 {
				if !expectBody {
					return nil, errors.New("无请求体时收到 body_chunk")
				}
				if int64(buf.Len())+int64(len(f.BodyChunk)) > maxBytes {
					return nil, errors.New("请求体超过插件配置上限")
				}
				buf.Write(f.BodyChunk)
			}
		case *pluginv1.ForwardRequest_BodyEnd:
			if f.BodyEnd {
				return buf.Bytes(), nil
			}
		case *pluginv1.ForwardRequest_Start:
			return nil, errors.New("重复请求元数据")
		}
	}
}

// responseStart（@0x10052c3d0）：http.Response → proto Start 帧。
func responseStart(resp *http.Response) *pluginv1.ForwardResponseStart {
	headers := resp.Header.Clone()
	// HTTP upstreams cannot attest plugin-generated WS transport metadata.
	headers.Del("X-Sub2api-Upstream-Transport")
	headers.Del("X-Sub2api-Plugin-Preflight-Sse")
	return &pluginv1.ForwardResponseStart{
		StatusCode:    int32(resp.StatusCode),
		Status:        resp.Status,
		Protocol:      resp.Proto,
		ProtocolMajor: int32(resp.ProtoMajor),
		ProtocolMinor: int32(resp.ProtoMinor),
		Headers:       headersToProto(headers),
		ContentLength: resp.ContentLength,
	}
}

// headersFromProto（@0x10052c4b0）：proto 头映射 → http.Header。
// 键规范化、丢弃 hop-by-hop、丢弃含 CRLF 的值（注入防护）。
func headersFromProto(in map[string]*pluginv1.HeaderValues) http.Header {
	out := make(http.Header)
	for k, hv := range in {
		key := textproto.CanonicalMIMEHeaderKey(strings.TrimSpace(k))
		if key == "" || isHopByHopHeader(key) {
			continue
		}
		for _, v := range hv.GetValues() {
			if strings.IndexAny(v, "\r\n") >= 0 {
				continue
			}
			out[key] = append(out[key], v)
		}
	}
	return out
}

// headersToProto（@0x10052c8d0）：http.Header → proto 头映射（镜像过滤）。
func headersToProto(in http.Header) map[string]*pluginv1.HeaderValues {
	out := make(map[string]*pluginv1.HeaderValues, len(in))
	for k, vv := range in {
		key := textproto.CanonicalMIMEHeaderKey(k)
		if key == "" || isHopByHopHeader(key) {
			continue
		}
		out[key] = &pluginv1.HeaderValues{Values: append([]string(nil), vv...)}
	}
	return out
}

// removeHopByHop（@0x10052cca0）。
func removeHopByHop(h http.Header) {
	for k := range h {
		if isHopByHopHeader(k) {
			delete(h, k)
		}
	}
}

// isHopByHopHeader（内联于二进制，8 个头）。
func isHopByHopHeader(name string) bool {
	switch name {
	case "TE", "Trailer", "Upgrade", "Connection", "Keep-Alive",
		"Transfer-Encoding", "Proxy-Authenticate", "Proxy-Authorization":
		return true
	}
	return false
}

// publicError（@0x10052cf70）：错误文案清洗后截断到 512 字节。
func publicError(err error) string {
	if err == nil {
		return ""
	}
	s := strings.TrimSpace(err.Error())
	if len(s) > 512 {
		s = s[:512]
	}
	return s
}
