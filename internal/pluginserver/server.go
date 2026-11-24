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
//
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
	"net/http/httptrace"
	"net/textproto"
	"net/url"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/codexcache"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluspool"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/timezone"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge"
	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

// 插件静态元数据（GetInfo，rodata 常量）。
const (
	pluginID      = "local.sub2api.openai-ws-sse-accelerator"
	pluginVersion = "0.4.3"
	capability    = "openai.oauth.outbound_transport.v1"
)

// OpenAI Responses-over-WebSocket 的 beta 开关头（值 31B @0x10059bf2b）。
// 这是整个插件的先决条件：上游 WS 端点仍在 beta 灰度。
const websocketsBeta = "responses_websockets=2026-02-06"

// Server 实现 TransportPluginServer。
type Server struct {
	pluginv1.UnimplementedTransportPluginServer // 仅提供 InitHostServices 的 Unimplemented（本插件不用宿主服务）

	mu               sync.RWMutex        // +0x00
	cfg              pluginconfig.Config // +0x18（ApplyConfig 写锁下整体替换）
	tp               *transport.Pool     // +0xc0 出站 HTTP 传输池
	wsp              *wsbridge.Pool      // +0xc8 WebSocket 连接池
	tz               *timezone.Prober    // v0.4.0：出口 IP 时区探测器（带单飞与缓存）
	instructionCache *codexcache.Cache   // 仅保存已完成响应链的指令版本证明
	plusPool         *pluspool.Router    // Plus 会话出口绑定与全池负载计数
}

// New 用默认配置构造 Server。
func New() *Server {
	cfg := pluginconfig.Default()
	tp := transport.New(cfg)
	wsp := wsbridge.New(cfg, tp)
	return &Server{cfg: cfg, tp: tp, wsp: wsp, tz: timezone.NewProber(), instructionCache: codexcache.New(codexcache.Options{}), plusPool: pluspool.New(pluspool.Options{})}
}

// Cache generations travel with the config snapshot, including in-flight turns.
func (s *Server) forwardConfig() (pluginconfig.Config, *codexcache.Cache) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cfg, s.instructionCache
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
	clearTZ := s.cfg.RequestTimezoneMode != cfg.RequestTimezoneMode ||
		!slices.Equal(s.cfg.RequestTimezoneProbeURLs, cfg.RequestTimezoneProbeURLs)
	if s.cfg.GPT62CacheDefaultInstructions != cfg.GPT62CacheDefaultInstructions {
		// Old requests retain their old cache; they cannot repopulate a new generation.
		s.instructionCache = codexcache.New(codexcache.Options{})
	}
	s.cfg = cfg
	s.tp.Apply(cfg)
	s.wsp.Apply(cfg)
	s.mu.Unlock()
	if clearTZ && s.tz != nil {
		s.tz.Clear()
	}
	return &pluginv1.ApplyConfigResponse{Applied: true, Message: "配置已原子应用"}, nil
}

// TestConfig（@0x100528480）：用临时池 Probe 一次，报告延迟；
// v0.4.0：在 request_timezone_mode=egress_auto 且出口确定（fixed/disabled）时，
// 顺带执行一次 3 秒出口时区实测并在成功消息中回显（探测失败仅告警不阻断）。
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

	msg := "传输配置可用"
	switch cfg.RequestTimezoneMode {
	case "fixed":
		msg = fmt.Sprintf("传输配置可用（固定时区：%s）", cfg.FixedRequestTimezone)
	case "egress_auto":
		switch cfg.ProxyMode {
		case "account":
			msg = "传输配置可用（出口时区将在实际请求时按账号代理识别）"
		case "fixed", "disabled":
			resolvedProxy, _, _ := cfg.ResolveProxy("")
			prober := s.tz
			if prober == nil {
				prober = timezone.NewProber()
			}
			if tz, perr := prober.ProbeDirect(ctx, resolvedProxy, cfg.RequestTimezoneProbeURLs); perr == nil && tz != "" {
				msg = fmt.Sprintf("传输配置可用（出口时区：%s）", tz)
			} else {
				msg = fmt.Sprintf("传输配置可用（出口时区探测告警：%s，请求将保留原时区）", publicError(perr))
			}
		}
	}
	if len(cfg.PlusProxyPools) != 0 {
		nodes := 0
		for _, pool := range cfg.PlusProxyPools {
			nodes += len(pool.ProxyURLs)
		}
		defaultPool := ""
		if cfg.PlusProxyDefaultPoolID != "" {
			defaultPool = "，默认池 " + cfg.PlusProxyDefaultPoolID
		}
		msg += fmt.Sprintf("；Plus 代理池结构有效（%d 池 / %d 节点 / %d 账号映射%s，未逐节点联网探测）", len(cfg.PlusProxyPools), nodes, len(cfg.PlusProxyAccounts), defaultPool)
	}
	return &pluginv1.TestConfigResponse{Success: true, Message: msg, LatencyMs: time.Since(start).Milliseconds()}, nil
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
	cfg, instructionCache := s.forwardConfig()
	body, err := receiveRequestBody(stream, start.GetHasBody(), cfg.MaxRequestBodyBytes)
	if err != nil {
		return sendForwardError(stream, "PLUGIN_REQUEST_BODY", publicError(err), false)
	}
	route, err := s.selectPlusRoute(start, body, cfg)
	if err != nil {
		return sendForwardError(stream, "PLUGIN_PLUS_PROXY_POOL", publicError(err), false)
	}
	if route != nil {
		defer route.lease.Release()
	}
	// Plus 池节点在请求发出前失败时换节点从头重试（出口变了，时区与缓存身份
	// 都要重算）；尝试过的节点全部失败才把错误交给宿主。
	for attempt := 1; ; attempt++ {
		failover := route != nil && attempt < maxPlusNodeAttempts && route.lease.CanFailover()
		nodeErr, err := s.forwardAttempt(stream, start, body, cfg, instructionCache, route, failover)
		if nodeErr == nil {
			return err
		}
		if !route.failover() {
			return sendForwardError(stream, "PLUGIN_UPSTREAM_TRANSPORT", publicError(nodeErr), false)
		}
	}
}

// forwardAttempt 执行一次 WS 优先、可回退 HTTP 的完整转发。failover 为真时，
// Plus 池节点在请求字节发出前的失败不写错误帧，而是作为 nodeErr 返回。
func (s *Server) forwardAttempt(
	stream pluginv1.TransportPlugin_ForwardServer,
	start *pluginv1.ForwardRequestStart,
	body []byte,
	cfg pluginconfig.Config,
	instructionCache *codexcache.Cache,
	route *plusRoute,
	failover bool,
) (nodeErr error, err error) {
	if eligibleForWebSocket(start, body, cfg) {
		started, wsSent, err := s.forwardWebSocket(stream, start, body, cfg, instructionCache, route)
		switch {
		case err == nil:
			return nil, nil
		case started:
			// 响应已开始（Start 帧已发出），无法回退
			return nil, sendForwardError(stream, "PLUGIN_WS_STREAM", publicError(err), true)
		case failover && !wsSent && plusNodeFailed(stream.Context(), err):
			return err, nil // 节点建连失败：换节点重试，而不是在同一节点回退 HTTP
		case route != nil && !wsSent && plusNodeFailed(stream.Context(), err):
			// 已无可换节点：记录节点失败；同一不可达节点上回退 HTTP 只会再等一次建连超时。
			route.lease.RecordFailure()
			return nil, sendForwardError(stream, "PLUGIN_UPSTREAM_TRANSPORT", publicError(err), false)
		case cfg.HTTPFallbackBeforeFirstEvent:
			return s.forwardHTTP(stream, start, body, cfg, wsSent, instructionCache, route, failover && !wsSent) // 首事件前失败 → 透明回退 HTTP
		default:
			return nil, sendForwardError(stream, "PLUGIN_WS_PREFLIGHT", publicError(err), wsSent)
		}
	}
	return s.forwardHTTP(stream, start, body, cfg, false, instructionCache, route, failover)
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
// 仅名单内账号走 WS，denylist 模式（v0.3.8）下名单内账号不走 WS；不走 WS
// 的 OpenAI OAuth 账号由 forwardHTTP 直转（ADR-0001）。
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
	var buf bytes.Buffer
	enc := json.NewEncoder(&buf)
	enc.SetEscapeHTML(false)
	if err := enc.Encode(m); err != nil {
		return nil, "", err
	}
	payload = bytes.TrimSuffix(buf.Bytes(), []byte{'\n'})
	return payload, strings.TrimSpace(prev), nil
}

// wsLease 是 forwardWebSocket 对连接租用的最小依赖，便于单测注入假实现。
// *wsbridge.Lease 天然满足该接口。
type wsLease interface {
	Write(ctx context.Context, data []byte) error
	Read(ctx context.Context) ([]byte, error)
	Release(sticky string)
	MarkBroken()
}

// nextEvent 取下一条上游事件文档：优先消费 pending 队列（同一条 WS 消息
// 拆出的多个 JSON 文档），否则读一条新消息并按需拆分拼接形态。
func nextEvent(lease wsLease, pending *[][]byte, ctx context.Context) ([]byte, error) {
	if len(*pending) > 0 {
		doc := (*pending)[0]
		*pending = (*pending)[1:]
		return doc, nil
	}
	data, err := lease.Read(ctx)
	if err != nil {
		return nil, err
	}
	if docs, repaired := splitConcatenatedJSONDocuments(data); repaired {
		*pending = docs[1:]
		return docs[0], nil
	}
	return data, nil
}

// readFirstEvent 在 first_event_timeout 窗口内取首个带 type 的事件文档。
// 无 type 的辅助消息直接跳过（对齐宿主原生转发器的 continue 语义）；
// 真非法 JSON 仍报错，维持首事件前的 HTTP 回退窗口。
func readFirstEvent(lease wsLease, ctx context.Context, pending *[][]byte) (doc []byte, typ, respID string, err error) {
	for {
		doc, err = nextEvent(lease, pending, ctx)
		if err != nil {
			return nil, "", "", err
		}
		typ, respID, err = parseEvent(doc)
		if err != nil {
			return nil, "", "", err
		}
		if typ != "" {
			return doc, typ, respID, nil
		}
	}
}

// forwardWebSocket（@0x100529770）—— 主力路径。
// 返回 started 表示响应 Start 帧是否已发给宿主（决定能否回退 HTTP）；
// sent 表示是否已向线上写出 WS 请求帧（用于回退或预检失败时的 RequestSent 契约）。
func (s *Server) forwardWebSocket(
	stream pluginv1.TransportPlugin_ForwardServer,
	start *pluginv1.ForwardRequestStart,
	body []byte,
	cfg pluginconfig.Config,
	instructionCache *codexcache.Cache,
	route *plusRoute,
) (started bool, sent bool, err error) {

	payload, prevID, err := prepareWebSocketPayload(body)
	if err != nil {
		return false, false, err
	}
	wsURL, err := websocketURL(start.GetUrl())
	if err != nil {
		return false, false, err
	}
	resolvedProxy, _, err := requestProxy(cfg, start, route)
	if err != nil {
		return false, false, err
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

	hasBodyTarget := cfg.RequestTimezoneMode != "off" && timezone.HasBodyTimezoneTarget(payload)
	var beforeDial wsbridge.BeforeDialFunc
	if cfg.RequestTimezoneMode != "off" {
		beforeDial = func(dctx context.Context, hdr http.Header) string {
			tz := s.resolveRequestTimezone(dctx, cfg, resolvedProxy, timezone.HasTimezoneHeader(hdr), hasBodyTarget)
			if tz != "" {
				timezone.RewriteHeaders(hdr, tz)
			}
			return tz
		}
	}

	ctx := stream.Context()
	var lease *wsbridge.Lease
	var handshake http.Header
	if route != nil {
		lease, handshake, err = s.wsp.AcquireRoute(ctx, wsURL, header,
			start.GetAccountId(), start.GetAccountConcurrency(), prevID,
			webSocketRequestScope(header, payload), beforeDial, cfg, route.route)
	} else {
		lease, handshake, err = s.wsp.AcquireWithBeforeDial(ctx, wsURL, header,
			start.GetAccountId(), start.GetAccountConcurrency(), start.GetProxyUrl(), prevID,
			webSocketRequestScope(header, payload), beforeDial)
	}
	if err != nil {
		return false, false, err
	}
	if route != nil && handshake != nil {
		route.lease.NodeReachable() // 新拨号成功：节点可达
	}

	// 任何非终态退出（含 panic 安全路径外的错误）都把连接标记为损坏。
	var completedOK bool
	defer func() {
		if !completedOK {
			lease.MarkBroken()
		}
	}()

	// Cache identity is derived from the acquired connection, not a stale config.
	var cachePending *codexcache.Pending
	if !lease.Redirected() {
		u, _ := url.Parse(start.GetUrl())
		cacheHeader := headersFromProto(start.GetHeaders())
		for k, v := range cfg.ExtraHeaders {
			cacheHeader.Set(k, v)
		}
		rewritten, prepared := prepareCachedInstructions(instructionCache, start, body, cfg, cacheHeader, lease.ProxyIdentity(), u.Host, routeKey(route))
		if prepared != nil {
			if updated, _, rewriteErr := prepareWebSocketPayload(rewritten); rewriteErr == nil {
				payload, cachePending = updated, prepared
			}
		}
	}

	// 按连接钉定时区（或固定时区）保守改写本轮 response.create 负载。
	if hasBodyTarget {
		var tz string
		switch cfg.RequestTimezoneMode {
		case "fixed":
			tz = cfg.FixedRequestTimezone
		case "egress_auto":
			tz = lease.Timezone()
			if tz == "" && s.tz != nil {
				// 建连时探测失败或前几轮无时区目标时，在此补探并钉定到本连接。
				if probed := s.tz.Resolve(ctx, resolvedProxy, cfg.RequestTimezoneProbeURLs); probed != "" {
					tz = lease.PinTimezone(probed)
				}
			}
		}
		if tz != "" {
			payload, _ = timezone.RewriteBody(payload, tz)
		}
	}

	// ---- 写请求（dial 超时约束写阶段）----
	sent = true
	wctx, cancelW := context.WithTimeout(ctx, time.Duration(cfg.DialTimeoutSeconds)*time.Second)
	err = lease.Write(wctx, payload)
	cancelW()
	if err != nil {
		return false, true, err
	}

	// ---- 首读（first_event_timeout_seconds 约束整个首事件窗口）----
	rctx, cancelR := context.WithTimeout(ctx, time.Duration(cfg.FirstEventTimeoutSeconds)*time.Second)
	var pending [][]byte
	doc, typ, respID, err := readFirstEvent(lease, rctx, &pending)
	cancelR()
	if err != nil {
		return false, true, err
	}
	if route != nil {
		route.lease.NodeReachable() // 复用连接收到事件才说明节点仍然可达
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
	respHeader.Set("X-Sub2api-Plugin-Preflight-Sse", "1")          // 告知宿主：本响应体是插件合成的 SSE
	respHeader.Set("X-Sub2api-Upstream-Transport", "websocket-v2") // 观测标记：实际走了 WS v2
	if err := stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_Start{Start: &pluginv1.ForwardResponseStart{
			StatusCode: 200, Status: "200 OK",
			Protocol: "HTTP/1.1", ProtocolMajor: 1, ProtocolMinor: 1,
			Headers: headersToProto(respHeader), ContentLength: -1,
		}},
	}); err != nil {
		return false, true, err
	}
	started = true

	// ---- 事件循环 ----
	streamStart := time.Now()
	var total int64
	var observer *codexcache.Observer
	if cachePending != nil {
		observer = codexcache.NewObserver("text/event-stream", cachePending.Model())
	}
	var routeObserver *codexcache.Observer
	if route != nil && !lease.Redirected() {
		routeObserver = codexcache.NewResponseObserver("text/event-stream")
	}
	terminal, lastID, err := pumpWSEvents(stream, lease, cfg, doc, typ, respID, &pending, &total, observer, routeObserver)
	if terminal == "" {
		return true, true, err
	}
	// 终态必须是消息内最后一个文档；仍有尾随文档的连接不可复用
	//（对齐宿主原生转发器对终态后尾随内容的处理）。
	if terminalReusable(terminal) && len(pending) == 0 {
		if observer != nil && err == nil {
			instructionCache.Complete(cachePending, observer.CompletedID())
		}
		if route != nil && routeObserver != nil && err == nil {
			route.lease.BindResponse(routeObserver.CompletedID())
		}
		lease.Release(strings.TrimSpace(lastID))
	} else {
		lease.MarkBroken()
	}
	completedOK = true
	return true, true, sendEnd(stream, total, streamStart)
}

// pumpWSEvents 事件循环：把上游事件文档逐条转成 SSE 帧写出，直到终态、
// 裸 error 事件或读取失败。返回 (terminal, lastID, err)：terminal 非空表示
// 正常终态（连接去留由调用方按 terminalReusable 与尾随文档决定）；terminal
// 为空表示错误路径，连接一律按损坏处理。
func pumpWSEvents(
	stream pluginv1.TransportPlugin_ForwardServer,
	lease wsLease,
	cfg pluginconfig.Config,
	doc []byte,
	typ, respID string,
	pending *[][]byte,
	total *int64,
	observers ...*codexcache.Observer,
) (terminal string, lastID string, err error) {
	lastID = respID
	for {
		for _, observer := range observers {
			observeWSDocument(observer, doc)
		}
		if err := sendSSEEvent(stream, doc, total); err != nil {
			return "", lastID, err
		}
		if isTerminal(typ) {
			return typ, lastID, nil
		}
		if typ == "error" {
			// 上游裸 error 事件不会跟终态事件。数据帧已原样转发（宿主中继
			// 会把它转成 response.failed 下发客户端），这里立即终止，而不是
			// 等读超时后以断流收场。
			return "", lastID, errors.New("上游 WebSocket error 事件")
		}
		// 读到下一条带 type 的事件为止；无 type 的辅助消息直接跳过、
		// 不下发（对齐宿主原生转发器的 continue 语义）。
		for {
			var rctx context.Context
			var cancelR context.CancelFunc
			if cfg.EventReadTimeoutSeconds > 0 {
				rctx, cancelR = context.WithTimeout(stream.Context(), time.Duration(cfg.EventReadTimeoutSeconds)*time.Second)
			} else {
				rctx, cancelR = stream.Context(), func() {}
			}
			doc, err = nextEvent(lease, pending, rctx)
			cancelR()
			if err != nil {
				return "", lastID, err
			}
			typ, respID, err = parseEvent(doc)
			if err != nil {
				return "", lastID, err
			}
			if typ != "" {
				break
			}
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
// v0.4.0：
//   - 按插件请求时区绑定配置改写已有时区头与 JSON 请求体；
//   - 通过 httptrace 区分是否已向链路写入请求字节：发包前命中死连接/建连失败
//     先清理本桶空闲连接并原地重拨一次，仍未发包即失败时按 priorSent 上报
//     RequestSent（纯 HTTP 路径为 false，允许宿主安全回退代理或切换账号）；
//     已发包后严守 RequestSent=true，绝不重放。
//
// v0.4.3：failover 为真时，Plus 池节点在请求字节发出前的失败不写错误帧，而是
// 作为 nodeErr 返回，由 Forward 换节点重试；复用空闲连接失败仍先原地重拨一次。
func (s *Server) forwardHTTP(
	stream pluginv1.TransportPlugin_ForwardServer,
	start *pluginv1.ForwardRequestStart,
	body []byte,
	cfg pluginconfig.Config,
	priorSent bool,
	instructionCache *codexcache.Cache,
	route *plusRoute,
	failover bool,
) (nodeErr error, err error) {
	ctx := stream.Context()
	req, err := buildHTTPRequest(ctx, start, body, cfg, route)
	if err != nil {
		return nil, sendForwardError(stream, "PLUGIN_PROXY", publicError(err), priorSent)
	}
	if cfg.RequestTimezoneMode != "off" {
		resolvedProxy, _, _ := requestProxy(cfg, start, route)
		isJSON := start.GetHasBody() && isJSONContentType(req.Header.Get("Content-Type"))
		hasHdr := timezone.HasTimezoneHeader(req.Header)
		hasBody := isJSON && timezone.HasBodyTimezoneTarget(body)
		if tz := s.resolveRequestTimezone(ctx, cfg, resolvedProxy, hasHdr, hasBody); tz != "" {
			timezone.RewriteHeaders(req.Header, tz)
			if hasBody {
				if rewritten, changed := timezone.RewriteBody(body, tz); changed {
					body = rewritten
					replaceRequestBody(req, body)
				}
			}
		}
	}
	client, release, _, proxyIdentity, err := s.acquireHTTPForRequest(start, cfg, route)
	if err != nil {
		return nil, sendForwardError(stream, "PLUGIN_PROXY", publicError(err), priorSent)
	}
	defer release()
	rewritten, cachePending := prepareCachedInstructions(instructionCache, start, body, cfg, req.Header, proxyIdentity, req.Host, routeKey(route))
	if cachePending != nil {
		body = rewritten
		replaceRequestBody(req, body)
	}

	reqStart := time.Now()
	resp, wrote, reused, err := doHTTPAttempt(client, req)
	// Plus 池只在复用的空闲连接失效时原地重拨：新建连接失败说明节点不可达，
	// 应换节点（或在已无可换节点时直接报错），不必再等一次建连超时。
	if err != nil && !wrote && ctx.Err() == nil && (reused || route == nil) {
		// 发包前失败（例如复用已死连接或建连抖动）：清理该桶空闲连接并安全重试一次。
		client.CloseIdleConnections()
		if retryReq, rerr := cloneRequestForRetry(req); rerr == nil {
			resp, wrote, reused, err = doHTTPAttempt(client, retryReq)
		}
	}
	// 收到响应，或在新建连接上写出请求，才说明节点可达；复用连接上的写出可能只进了缓冲。
	if route != nil && (err == nil || wrote && !reused) {
		route.lease.NodeReachable()
	}
	if err != nil {
		if route != nil && !wrote && ctx.Err() == nil {
			if failover {
				return err, nil
			}
			route.lease.RecordFailure()
		}
		return nil, sendForwardError(stream, "PLUGIN_UPSTREAM_TRANSPORT", publicError(err), priorSent || wrote)
	}
	if resp == nil {
		return nil, sendForwardError(stream, "PLUGIN_EMPTY_RESPONSE", "上游未返回响应", true)
	}
	defer resp.Body.Close()
	var observer, routeObserver *codexcache.Observer
	originalResponse := resp.StatusCode == http.StatusOK && resp.Header.Get("Content-Encoding") == "" &&
		resp.Request != nil && resp.Request.Response == nil && resp.Request.Method == http.MethodPost &&
		resp.Request.URL.String() == req.URL.String() && resp.Request.Host == req.Host
	if cachePending != nil && originalResponse {
		observer = codexcache.NewObserver(resp.Header.Get("Content-Type"), cachePending.Model())
	}
	if route != nil && originalResponse {
		routeObserver = codexcache.NewResponseObserver(resp.Header.Get("Content-Type"))
	}
	if err := stream.Send(&pluginv1.ForwardResponse{
		Frame: &pluginv1.ForwardResponse_Start{Start: responseStart(resp)},
	}); err != nil {
		return nil, err
	}
	var total int64
	buf := make([]byte, 32768)
	for {
		n, err := resp.Body.Read(buf)
		if n > 0 {
			if observer != nil {
				observer.Write(buf[:n])
			}
			if routeObserver != nil {
				routeObserver.Write(buf[:n])
			}
			chunk := append([]byte(nil), buf[:n]...)
			if err := stream.Send(&pluginv1.ForwardResponse{
				Frame: &pluginv1.ForwardResponse_BodyChunk{BodyChunk: chunk},
			}); err != nil {
				return nil, err
			}
			total += int64(n)
		}
		if err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			return nil, sendForwardError(stream, "PLUGIN_RESPONSE_READ", publicError(err), true)
		}
	}
	if observer != nil {
		instructionCache.Complete(cachePending, observer.CompletedID())
	}
	if route != nil && routeObserver != nil {
		route.lease.BindResponse(routeObserver.CompletedID())
	}
	return nil, sendEnd(stream, total, reqStart)
}

func (s *Server) resolveRequestTimezone(ctx context.Context, cfg pluginconfig.Config, proxyURL *url.URL, hasHeader, hasBody bool) string {
	switch cfg.RequestTimezoneMode {
	case "fixed":
		return cfg.FixedRequestTimezone
	case "egress_auto":
		if (!hasHeader && !hasBody) || s.tz == nil {
			return ""
		}
		return s.tz.Resolve(ctx, proxyURL, cfg.RequestTimezoneProbeURLs)
	default:
		return ""
	}
}

func isJSONContentType(ct string) bool {
	ct = strings.TrimSpace(strings.ToLower(ct))
	return ct == "" || strings.HasPrefix(ct, "application/json")
}

// doHTTPAttempt 执行一次请求，并报告请求字节是否已写出、是否复用了空闲连接。
func doHTTPAttempt(client *http.Client, req *http.Request) (*http.Response, bool, bool, error) {
	var wrote, reused atomic.Bool
	trace := &httptrace.ClientTrace{
		GotConn:      func(info httptrace.GotConnInfo) { reused.Store(info.Reused) },
		WroteHeaders: func() { wrote.Store(true) },
		WroteRequest: func(info httptrace.WroteRequestInfo) {
			if info.Err == nil {
				wrote.Store(true)
			}
		},
	}
	traced := req.WithContext(httptrace.WithClientTrace(req.Context(), trace))
	resp, err := client.Do(traced)
	return resp, wrote.Load(), reused.Load(), err
}

func cloneRequestForRetry(req *http.Request) (*http.Request, error) {
	clone := req.Clone(req.Context())
	if req.GetBody != nil {
		body, err := req.GetBody()
		if err != nil {
			return nil, err
		}
		clone.Body = body
	}
	return clone, nil
}

// ---------- 辅助函数 ----------

// buildHTTPRequest（@0x10052b460）：proto Start 帧 → http.Request。
func buildHTTPRequest(ctx context.Context, start *pluginv1.ForwardRequestStart, body []byte, cfg pluginconfig.Config, route *plusRoute) (*http.Request, error) {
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
	if _, _, err := requestProxy(cfg, start, route); err != nil {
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
// 解码目标经类型元数据（@0x100b87500）确证为
//
//	struct {
//		Type     string `json:"type"`
//		Response struct {
//			ID string `json:"id"`
//		} `json:"response"`
//	}
//
// 即 response ID 取自嵌套的 response.id（用于连接粘性注册）。v0.3.3 及以前
// 误还原为顶层 response 字符串：真实事件的 response 是对象，解码报类型
// 不匹配，每条 WS 流都在 response.created 处失败。
//
// v0.3.2 偏离原版：缺少 type 不再报错。上游存在不带 type 的辅助消息，
// 宿主原生转发器对其直接 continue；原版把它当致命错误会在响应中途断流。
// 调用方拿到空 typ 时跳过该事件。
//
// v0.3.3：容忍首部 BOM 与前后空白；解析失败时把解码错误与原始字节预览
// 带进错误文案。
//
// v0.3.4 偏离原版：response / response.id 形态异常时只取 type、不报错。
// 事件本体原样转发，插件只用 type 判终态、用 response.id 做粘性，
// 字段形态不符不值得中断整条流。
func parseEvent(data []byte) (typ string, responseID string, err error) {
	trimmed := trimJSONPrefix(data)
	var ev struct {
		Type     string `json:"type"`
		Response struct {
			ID string `json:"id"`
		} `json:"response"`
	}
	if json.Unmarshal(trimmed, &ev) == nil {
		return strings.TrimSpace(ev.Type), strings.TrimSpace(ev.Response.ID), nil
	}
	var typeOnly struct {
		Type string `json:"type"`
	}
	if err := json.Unmarshal(trimmed, &typeOnly); err != nil {
		preview := trimmed
		if len(preview) > 100 {
			preview = preview[:100]
		}
		return "", "", fmt.Errorf("上游 WebSocket 事件解析失败（%v），前 %d 字节: %+q", err, len(preview), preview)
	}
	return strings.TrimSpace(typeOnly.Type), "", nil
}

// grpcSendChunkBytes 限制单条 gRPC ForwardResponse 消息的字节数。
// 宿主与插件两侧都经 hcplugin.DefaultGRPCServer 创建 gRPC 端点，未调大
// 默认 4 MiB 消息上限；而单条上游事件允许到 max_websocket_message_bytes
// （默认 16 MiB）。超限的 stream.Send 会中途失败并断流，因此 SSE 帧按
// 1 MiB 分多次 BodyChunk 发送——宿主侧把 BodyChunk 当字节流拼接，
// SSE 帧跨块对其解析透明。
const grpcSendChunkBytes = 1 << 20

// sendSSEEvent（@0x10052bdd0）：把上游事件原样包成 `data: <json>\n\n` 帧。
// 注意没有 event: 行——事件名靠 JSON 的 type 字段传达。
func sendSSEEvent(stream pluginv1.TransportPlugin_ForwardServer, data []byte, total *int64) error {
	buf := make([]byte, 0, 6+len(data))
	buf = append(buf, "data: "...)
	buf = append(buf, data...)
	buf = append(buf, '\n', '\n')
	frameLen := len(buf)
	for len(buf) > 0 {
		n := min(len(buf), grpcSendChunkBytes)
		if err := stream.Send(&pluginv1.ForwardResponse{
			Frame: &pluginv1.ForwardResponse_BodyChunk{BodyChunk: buf[:n]},
		}); err != nil {
			return err
		}
		buf = buf[n:]
	}
	*total += int64(frameLen)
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
// v0.3.4：结果强制为合法 UTF-8（截断可能切开多字节字符）——proto3 string
// 字段拒绝非法 UTF-8，错误帧会 Marshal 失败并被 sendForwardError 静默丢弃。
func publicError(err error) string {
	if err == nil {
		return ""
	}
	s := strings.TrimSpace(err.Error())
	if len(s) > 512 {
		s = s[:512]
	}
	return strings.ToValidUTF8(s, "")
}
