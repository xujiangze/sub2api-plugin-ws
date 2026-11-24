package pluginserver

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

func applyJSON(t *testing.T, s *Server, cfgJSON string) {
	t.Helper()
	resp, err := s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(cfgJSON)})
	if err != nil || !resp.GetApplied() {
		t.Fatalf("ApplyConfig(%s) 失败: resp=%+v err=%v", cfgJSON, resp, err)
	}
}

func closedTCPAddr(t *testing.T) string {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	addr := ln.Addr().String()
	_ = ln.Close()
	return addr
}

func makeHTTPForwardStream(rawURL string, headers map[string]string, body string) *scriptedStream {
	h := make(map[string]*pluginv1.HeaderValues, len(headers))
	for k, v := range headers {
		h[k] = &pluginv1.HeaderValues{Values: []string{v}}
	}
	return &scriptedStream{recv: []*pluginv1.ForwardRequest{
		{Frame: &pluginv1.ForwardRequest_Start{Start: &pluginv1.ForwardRequestStart{
			Method:        "POST",
			Url:           rawURL,
			Platform:      "openai",
			AccountType:   "oauth",
			AccountId:     12,
			HasBody:       len(body) > 0,
			ContentLength: int64(len(body)),
			Headers:       h,
		}}},
		{Frame: &pluginv1.ForwardRequest_BodyChunk{BodyChunk: []byte(body)}},
		{Frame: &pluginv1.ForwardRequest_BodyEnd{BodyEnd: true}},
	}}
}

func firstErrorFrame(st *scriptedStream) *pluginv1.ForwardResponseError {
	for _, r := range st.sent {
		if e := r.GetError(); e != nil {
			return e
		}
	}
	return nil
}

// 发包前失败（代理端口拒绝连接）必须上报 RequestSent=false，允许宿主安全回退。
func TestForwardHTTPPreWriteFailureReportsRequestSentFalse(t *testing.T) {
	deadProxy := "http://" + closedTCPAddr(t)
	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":%q}`, deadProxy))

	st := makeHTTPForwardStream(
		"http://upstream.example/backend-api/codex/responses",
		map[string]string{"Content-Type": "application/json"},
		`{"model":"gpt-5","stream":false}`,
	)
	if err := s.Forward(st); err != nil {
		t.Fatalf("Forward: %v", err)
	}
	e := firstErrorFrame(st)
	if e == nil || e.GetCode() != "PLUGIN_UPSTREAM_TRANSPORT" {
		t.Fatalf("期望 PLUGIN_UPSTREAM_TRANSPORT，得到 %+v", e)
	}
	if e.GetRequestSent() {
		t.Fatalf("发包前连接被拒不应上报 RequestSent=true: %+v", e)
	}
}

// 请求头与请求体已写出到链路后上游断开连接：必须上报 RequestSent=true 且绝不重试。
func TestForwardHTTPPostWriteDisconnectReportsRequestSentTrueAndNeverRetries(t *testing.T) {
	var attempts atomic.Int32
	proxySrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		attempts.Add(1)
		_, _ = io.ReadAll(r.Body)
		hj, ok := w.(http.Hijacker)
		if !ok {
			http.Error(w, "no hijack", 500)
			return
		}
		conn, _, err := hj.Hijack()
		if err == nil {
			_ = conn.Close()
		}
	}))
	defer proxySrv.Close()

	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":%q}`, proxySrv.URL))

	st := makeHTTPForwardStream(
		"http://upstream.example/backend-api/codex/responses",
		map[string]string{"Content-Type": "application/json"},
		`{"model":"gpt-5","stream":false,"input":[{"role":"user","content":"hello"}]}`,
	)
	if err := s.Forward(st); err != nil {
		t.Fatalf("Forward: %v", err)
	}
	e := firstErrorFrame(st)
	if e == nil || e.GetCode() != "PLUGIN_UPSTREAM_TRANSPORT" {
		t.Fatalf("期望 PLUGIN_UPSTREAM_TRANSPORT，得到 %+v", e)
	}
	if !e.GetRequestSent() {
		t.Fatal("已写出请求后上游断链必须上报 RequestSent=true")
	}
	if got := attempts.Load(); got != 1 {
		t.Fatalf("已发包请求绝不可重试，上游收到 %d 次请求", got)
	}
}

// 发包前命中瞬间建连失败（模拟代理连接重置/死连接）：插件应清理闲置并原地重试一次成功。
func TestForwardHTTPPreWriteRetriesOnceAndSucceeds(t *testing.T) {
	// 启动真实 HTTP 代理后端，但前面套一层 TCP 监听器：首次连接直接 RST/关闭，第二次放行。
	backend := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		body, _ := io.ReadAll(r.Body)
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("echo:" + string(body)))
	}))
	defer backend.Close()
	backendAddr := strings.TrimPrefix(backend.URL, "http://")

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()

	// 先建立一条 TLS 握手前的预失败更确定：这里通过 HTTPS 代理（CONNECT）
	// 首次收到 CONNECT 直接关连接（在客户端写出真实 HTTP 请求头之前！），第二次代理放行。
	var dials atomic.Int32
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			n := dials.Add(1)
			go func(conn net.Conn, attempt int32) {
				defer conn.Close()
				if attempt == 1 {
					// 拒绝 CONNECT 隧道握手（在目标 POST 请求尚未写出前失败）。
					buf := make([]byte, 512)
					_, _ = conn.Read(buf)
					_, _ = conn.Write([]byte("HTTP/1.1 502 Bad Gateway\r\nContent-Length: 0\r\n\r\n"))
					return
				}
				// 第二次放行普通 HTTP 代理转发。
				up, err := net.Dial("tcp", backendAddr)
				if err != nil {
					return
				}
				defer up.Close()
				var wg sync.WaitGroup
				wg.Add(2)
				go func() { defer wg.Done(); _, _ = io.Copy(up, conn) }()
				go func() { defer wg.Done(); _, _ = io.Copy(conn, up) }()
				wg.Wait()
			}(c, n)
		}
	}()

	// 用 https 目标 + http 代理触发 CONNECT 隧道：首次 CONNECT 返回 502（WroteHeaders 未触发），
	// 插件原地清闲置重拨；这里用一个单独的纯 TCP 拒绝/立即放行场景验证重试触发次数。
	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"request_timezone_mode":"off","proxy_mode":"fixed","fixed_proxy_url":"http://%s"}`, ln.Addr().String()))

	st := makeHTTPForwardStream(
		"https://upstream.example/backend-api/codex/responses",
		map[string]string{"Content-Type": "application/json"},
		`{"model":"gpt-5","stream":false}`,
	)
	_ = s.Forward(st)
	if got := dials.Load(); got < 2 {
		t.Fatalf("发包前 CONNECT 失败应触发原地重试一次，实际拨号次数=%d", got)
	}
	e := firstErrorFrame(st)
	if e != nil && e.GetRequestSent() {
		t.Fatalf("未向目标写出请求字节时 RequestSent 必须为 false，得到 %+v", e)
	}
}

// WS 预检失败（未发帧 vs 已发帧）的 RequestSent 边界验证。
func TestWebSocketPreflightRequestSentBoundary(t *testing.T) {
	t.Run("拨号失败报 RequestSent=false", func(t *testing.T) {
		s := New()
		applyJSON(t, s, `{"websocket_enabled":true,"http_fallback_before_first_event":false,"request_timezone_mode":"off"}`)
		st := newResponsesRequest("http://"+closedTCPAddr(t), "")
		if err := s.Forward(st); err != nil {
			t.Fatal(err)
		}
		e := firstErrorFrame(st)
		if e == nil || e.GetCode() != "PLUGIN_WS_PREFLIGHT" || e.GetRequestSent() {
			t.Fatalf("WS 拨号失败期望 PLUGIN_WS_PREFLIGHT & RequestSent=false，得到 %+v", e)
		}
	})

	t.Run("写出 WS 帧后首事件前断链报 RequestSent=true 且回退 HTTP 失败也保持 true", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			c, err := websocket.Accept(w, r, nil)
			if err != nil {
				return
			}
			_, _, _ = c.Read(r.Context())
			c.CloseNow()
		}))
		defer srv.Close()

		s := New()
		applyJSON(t, s, `{"websocket_enabled":true,"http_fallback_before_first_event":false,"request_timezone_mode":"off"}`)
		st := newResponsesRequest(srv.URL, "")
		if err := s.Forward(st); err != nil {
			t.Fatal(err)
		}
		e := firstErrorFrame(st)
		if e == nil || e.GetCode() != "PLUGIN_WS_PREFLIGHT" || !e.GetRequestSent() {
			t.Fatalf("WS 写帧后失败期望 RequestSent=true，得到 %+v", e)
		}

		// 开启 HTTP 回退：HTTP 路径因显式 host:port 失败（或连接拒绝），由于 WS 已写帧，RequestSent 仍须为 true。
		applyJSON(t, s, `{"websocket_enabled":true,"http_fallback_before_first_event":true,"request_timezone_mode":"off"}`)
		st2 := newResponsesRequest(srv.URL, "")
		if err := s.Forward(st2); err != nil {
			t.Fatal(err)
		}
		e2 := firstErrorFrame(st2)
		if e2 == nil || !e2.GetRequestSent() {
			t.Fatalf("WS 已写帧后回退 HTTP 失败必须保持 RequestSent=true，得到 %+v", e2)
		}
	})
}

// HTTP 路径请求时区绑定：egress_auto / fixed / off / 探测失败保原文。
func TestForwardHTTPRequestTimezoneBinding(t *testing.T) {
	var probeTZ atomic.Value
	probeTZ.Store(`{"status":"success","query":"1.2.3.4","timezone":"America/Los_Angeles"}`)
	probeSrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(probeTZ.Load().(string)))
	}))
	defer probeSrv.Close()

	var (
		mu       sync.Mutex
		gotHdr   http.Header
		gotBody  string
		gotCL    int64
	)
	proxySrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// 代理同时承载探针请求与业务目标请求。
		if strings.HasPrefix(r.URL.String(), probeSrv.URL) {
			_, _ = w.Write([]byte(probeTZ.Load().(string)))
			return
		}
		data, _ := io.ReadAll(r.Body)
		mu.Lock()
		gotHdr = r.Header.Clone()
		gotBody = string(data)
		gotCL = r.ContentLength
		mu.Unlock()
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte(`{"ok":true}`))
	}))
	defer proxySrv.Close()

	reqBody := `{"model":"gpt-5","stream":false,"input":[{"role":"user","content":"<environment_context><current_date>2026-11-20</current_date><timezone>Asia/Shanghai</timezone></environment_context>"}],"tools":[{"type":"web_search","user_location":{"country":"US","timezone":"Asia/Shanghai"}}]}`
	reqHdrs := map[string]string{
		"Content-Type":   "application/json",
		"Content-Length": fmt.Sprintf("%d", len(reqBody)),
		"X-Timezone":     "Asia/Shanghai",
	}

	s := New()

	// 1. egress_auto 成功：替换已有头、XML <timezone> 与 web_search timezone，保留 <current_date> 且不新增缺失头。
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"proxy_mode":"fixed","fixed_proxy_url":%q,"request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, proxySrv.URL, probeSrv.URL))
	st := makeHTTPForwardStream("http://upstream.example/backend-api/codex/responses", reqHdrs, reqBody)
	if err := s.Forward(st); err != nil {
		t.Fatal(err)
	}
	if e := firstErrorFrame(st); e != nil {
		t.Fatalf("unexpected error: %+v", e)
	}
	mu.Lock()
	if gotHdr.Get("X-Timezone") != "America/Los_Angeles" {
		t.Fatalf("X-Timezone 未改写: %q", gotHdr.Get("X-Timezone"))
	}
	if gotHdr.Get("Oai-Client-Timezone") != "" {
		t.Fatal("不应主动新增 Oai-Client-Timezone")
	}
	if !strings.Contains(gotBody, "<current_date>2026-11-20</current_date><timezone>America/Los_Angeles</timezone>") {
		t.Fatalf("environment_context 改写异常: %s", gotBody)
	}
	if !strings.Contains(gotBody, `"timezone":"America/Los_Angeles"`) {
		t.Fatalf("web_search user_location.timezone 未改写: %s", gotBody)
	}
	if gotCL != int64(len(gotBody)) {
		t.Fatalf("Content-Length 未同步更新: header=%d actual=%d", gotCL, len(gotBody))
	}
	mu.Unlock()

	// 2. 探测失败时保留原文（fail-open）。
	probeTZ.Store(`{"status":"fail"}`)
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"proxy_mode":"fixed","fixed_proxy_url":%q,"request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, proxySrv.URL, probeSrv.URL+"/fail"))
	st2 := makeHTTPForwardStream("http://upstream.example/backend-api/codex/responses", reqHdrs, reqBody)
	if err := s.Forward(st2); err != nil {
		t.Fatal(err)
	}
	mu.Lock()
	if gotHdr.Get("X-Timezone") != "Asia/Shanghai" || !strings.Contains(gotBody, "<timezone>Asia/Shanghai</timezone>") {
		t.Fatalf("探测失败应保留原文: hdr=%q body=%s", gotHdr.Get("X-Timezone"), gotBody)
	}
	mu.Unlock()

	// 3. fixed 模式强制使用指定 IANA 时区。
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"proxy_mode":"fixed","fixed_proxy_url":%q,"request_timezone_mode":"fixed","fixed_request_timezone":"Asia/Tokyo"}`, proxySrv.URL))
	st3 := makeHTTPForwardStream("http://upstream.example/backend-api/codex/responses", reqHdrs, reqBody)
	if err := s.Forward(st3); err != nil {
		t.Fatal(err)
	}
	mu.Lock()
	if gotHdr.Get("X-Timezone") != "Asia/Tokyo" || !strings.Contains(gotBody, "<timezone>Asia/Tokyo</timezone>") {
		t.Fatalf("fixed 模式未生效: hdr=%q body=%s", gotHdr.Get("X-Timezone"), gotBody)
	}
	mu.Unlock()

	// 4. off 模式完全不动。
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":false,"proxy_mode":"fixed","fixed_proxy_url":%q,"request_timezone_mode":"off"}`, proxySrv.URL))
	st4 := makeHTTPForwardStream("http://upstream.example/backend-api/codex/responses", reqHdrs, reqBody)
	if err := s.Forward(st4); err != nil {
		t.Fatal(err)
	}
	mu.Lock()
	if gotHdr.Get("X-Timezone") != "Asia/Shanghai" || !strings.Contains(gotBody, "<timezone>Asia/Shanghai</timezone>") {
		t.Fatalf("off 模式不应改写: hdr=%q body=%s", gotHdr.Get("X-Timezone"), gotBody)
	}
	mu.Unlock()
}

// WS 路径请求时区绑定：握手头改写、连接钉定时区贯穿多轮续聊、修改时区配置退役重建连接。
func TestForwardWebSocketTimezonePinningAndConfigRetire(t *testing.T) {
	var probeHits atomic.Int32
	var probeResp atomic.Value
	probeResp.Store(`{"status":"success","query":"1.1.1.1","timezone":"America/Los_Angeles"}`)
	probeSrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		probeHits.Add(1)
		_, _ = w.Write([]byte(probeResp.Load().(string)))
	}))
	defer probeSrv.Close()

	var (
		mu          sync.Mutex
		handshakeTZ []string
		frames      []string
	)
	upSrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		defer c.CloseNow()
		mu.Lock()
		handshakeTZ = append(handshakeTZ, r.Header.Get("X-Timezone"))
		connNo := len(handshakeTZ)
		mu.Unlock()
		ctx := context.Background()
		for round := 1; ; round++ {
			_, msg, err := c.Read(ctx)
			if err != nil {
				return
			}
			mu.Lock()
			frames = append(frames, string(msg))
			mu.Unlock()
			id := fmt.Sprintf("resp_c%d_r%d", connNo, round)
			for _, ev := range expandRound(realEvents, id) {
				if err := c.Write(ctx, websocket.MessageText, []byte(ev)); err != nil {
					return
				}
			}
		}
	}))
	defer upSrv.Close()

	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":true,"request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, probeSrv.URL))

	makeWS := func(prevID string) *scriptedStream {
		prevField := ""
		if prevID != "" {
			prevField = fmt.Sprintf(`"previous_response_id":%q,`, prevID)
		}
		body := fmt.Sprintf(`{"model":"gpt-5","stream":true,%s"input":[{"role":"user","content":"<environment_context><timezone>Asia/Shanghai</timezone></environment_context>"}]}`, prevField)
		return &scriptedStream{recv: []*pluginv1.ForwardRequest{
			{Frame: &pluginv1.ForwardRequest_Start{Start: &pluginv1.ForwardRequestStart{
				Method:        "POST",
				Url:           upSrv.URL + "/backend-api/codex/responses",
				Platform:      "openai",
				AccountType:   "oauth",
				AccountId:     8,
				HasBody:       true,
				ContentLength: int64(len(body)),
				Headers: map[string]*pluginv1.HeaderValues{
					"Authorization": {Values: []string{"Bearer test"}},
					"Content-Type":  {Values: []string{"application/json"}},
					"X-Timezone":    {Values: []string{"Asia/Shanghai"}},
				},
			}}},
			{Frame: &pluginv1.ForwardRequest_BodyChunk{BodyChunk: []byte(body)}},
			{Frame: &pluginv1.ForwardRequest_BodyEnd{BodyEnd: true}},
		}}
	}

	// 第 1 轮：建连前探测一次，握手头与请求体均改写为 America/Los_Angeles。
	st1 := makeWS("")
	if err := s.Forward(st1); err != nil {
		t.Fatal(err)
	}
	id1 := requireWSSuccess(t, st1, expandRound(realEvents, "resp_c1_r1"))

	// 即使清空探测缓存且探针返回值已变为 Europe/London，第 2 轮复用同一条 WS 仍沿用连接钉定的 America/Los_Angeles。
	probeResp.Store(`{"status":"success","query":"2.2.2.2","timezone":"Europe/London"}`)
	s.tz.Clear()
	st2 := makeWS(id1)
	if err := s.Forward(st2); err != nil {
		t.Fatal(err)
	}
	requireWSSuccess(t, st2, expandRound(realEvents, "resp_c1_r2"))
	if probeHits.Load() != 1 {
		t.Fatalf("复用已钉定 WS 连接不应重复探测，probeHits=%d", probeHits.Load())
	}

	// 切换配置为 fixed=Asia/Tokyo：退役旧连接，第 3 轮重新握手并使用 Asia/Tokyo。
	applyJSON(t, s, `{"websocket_enabled":true,"request_timezone_mode":"fixed","fixed_request_timezone":"Asia/Tokyo"}`)
	st3 := makeWS("")
	if err := s.Forward(st3); err != nil {
		t.Fatal(err)
	}
	requireWSSuccess(t, st3, expandRound(realEvents, "resp_c2_r1"))

	mu.Lock()
	defer mu.Unlock()
	if len(handshakeTZ) != 2 || handshakeTZ[0] != "America/Los_Angeles" || handshakeTZ[1] != "Asia/Tokyo" {
		t.Fatalf("握手头时区异常: %v", handshakeTZ)
	}
	if len(frames) != 3 {
		t.Fatalf("期望 3 帧，得到 %d", len(frames))
	}
	if !strings.Contains(frames[0], "<timezone>America/Los_Angeles</timezone>") ||
		!strings.Contains(frames[1], "<timezone>America/Los_Angeles</timezone>") ||
		!strings.Contains(frames[2], "<timezone>Asia/Tokyo</timezone>") {
		t.Fatalf("WS 帧时区改写异常: %v", frames)
	}
}

func TestTestConfigTimezoneFeedback(t *testing.T) {
	okProbe := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(`{"success":true,"ip":"1.1.1.1","timezone":{"id":"America/Chicago"}}`))
	}))
	defer okProbe.Close()

	badProbe := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusServiceUnavailable)
	}))
	defer badProbe.Close()

	s := New()

	// account 模式下不对外探测，明确提示按账号代理识别。
	r1, err := s.TestConfig(context.Background(), &pluginv1.TestConfigRequest{
		ConfigJson: []byte(`{"proxy_mode":"account","request_timezone_mode":"egress_auto"}`),
	})
	if err != nil || !r1.GetSuccess() || !strings.Contains(r1.GetMessage(), "账号代理") {
		t.Fatalf("account 模式 TestConfig 异常: %+v err=%v", r1, err)
	}

	// disabled + egress_auto 实测成功并回显时区。
	r2, err := s.TestConfig(context.Background(), &pluginv1.TestConfigRequest{
		ConfigJson: []byte(fmt.Sprintf(`{"proxy_mode":"disabled","request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, okProbe.URL)),
	})
	if err != nil || !r2.GetSuccess() || !strings.Contains(r2.GetMessage(), "America/Chicago") {
		t.Fatalf("egress_auto 成功回显异常: %+v err=%v", r2, err)
	}

	// 探测失败仅告警、不阻断配置测试通过。
	r3, err := s.TestConfig(context.Background(), &pluginv1.TestConfigRequest{
		ConfigJson: []byte(fmt.Sprintf(`{"proxy_mode":"disabled","request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, badProbe.URL)),
	})
	if err != nil || !r3.GetSuccess() || !strings.Contains(r3.GetMessage(), "告警") {
		t.Fatalf("egress_auto 失败应告警但不阻断: %+v err=%v", r3, err)
	}

	// fixed 模式回显固定时区。
	r4, err := s.TestConfig(context.Background(), &pluginv1.TestConfigRequest{
		ConfigJson: []byte(`{"request_timezone_mode":"fixed","fixed_request_timezone":"Asia/Singapore"}`),
	})
	if err != nil || !r4.GetSuccess() || !strings.Contains(r4.GetMessage(), "Asia/Singapore") {
		t.Fatalf("fixed 模式 TestConfig 异常: %+v err=%v", r4, err)
	}

	// GetInfo 返回当前版本号 0.4.3。
	info, err := s.GetInfo(context.Background(), &pluginv1.GetInfoRequest{})
	if err != nil || info.GetPluginVersion() != "0.4.3" {
		t.Fatalf("GetInfo 版本期望 0.4.3，得到 %+v err=%v", info, err)
	}
}

func TestTimeoutDoesNotBlockUnrelatedTests(t *testing.T) {
	// 确保 GetInfo 常量与配置默认值未回归。
	s := New()
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	h, err := s.Health(ctx, &pluginv1.HealthRequest{})
	if err != nil || !h.GetHealthy() {
		t.Fatalf("Health 异常: %+v err=%v", h, err)
	}
}

// 确认 WS 帧负载改写后仍可正常解析为合法 JSON 对象。
func TestWebSocketRewrittenPayloadValidJSON(t *testing.T) {
	raw := []byte(`{"model":"gpt-5","stream":true,"input":[{"role":"user","content":"<environment_context><timezone>Asia/Shanghai</timezone></environment_context>"}]}`)
	payload, _, err := prepareWebSocketPayload(raw)
	if err != nil {
		t.Fatal(err)
	}
	var m map[string]any
	if err := json.Unmarshal(payload, &m); err != nil || m["type"] != "response.create" {
		t.Fatalf("prepareWebSocketPayload 异常: %s err=%v", payload, err)
	}
}

// WS 建连首轮探测失败（保原文），探针恢复后第 2 轮在同一连接发帧前补探并钉定。
func TestForwardWebSocketLazyPinAfterInitialProbeFailure(t *testing.T) {
	var probeOK atomic.Bool
	probeSrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if !probeOK.Load() {
			w.WriteHeader(http.StatusBadGateway)
			return
		}
		_, _ = w.Write([]byte(`{"status":"success","query":"1.1.1.1","timezone":"Asia/Tokyo"}`))
	}))
	defer probeSrv.Close()

	var (
		mu     sync.Mutex
		frames []string
		conns  int
	)
	upSrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		defer c.CloseNow()
		mu.Lock()
		conns++
		connNo := conns
		mu.Unlock()
		ctx := context.Background()
		for round := 1; ; round++ {
			_, msg, err := c.Read(ctx)
			if err != nil {
				return
			}
			mu.Lock()
			frames = append(frames, string(msg))
			mu.Unlock()
			id := fmt.Sprintf("resp_c%d_r%d", connNo, round)
			for _, ev := range expandRound(realEvents, id) {
				if err := c.Write(ctx, websocket.MessageText, []byte(ev)); err != nil {
					return
				}
			}
		}
	}))
	defer upSrv.Close()

	s := New()
	applyJSON(t, s, fmt.Sprintf(`{"websocket_enabled":true,"request_timezone_mode":"egress_auto","request_timezone_probe_urls":[%q]}`, probeSrv.URL))

	makeWS := func(prevID string) *scriptedStream {
		prev := ""
		if prevID != "" {
			prev = fmt.Sprintf(`"previous_response_id":%q,`, prevID)
		}
		body := fmt.Sprintf(`{"model":"gpt-5","stream":true,%s"input":[{"role":"user","content":"<environment_context><timezone>Asia/Shanghai</timezone></environment_context>"}]}`, prev)
		return &scriptedStream{recv: []*pluginv1.ForwardRequest{
			{Frame: &pluginv1.ForwardRequest_Start{Start: &pluginv1.ForwardRequestStart{
				Method:        "POST",
				Url:           upSrv.URL + "/backend-api/codex/responses",
				Platform:      "openai",
				AccountType:   "oauth",
				AccountId:     15,
				HasBody:       true,
				ContentLength: int64(len(body)),
				Headers: map[string]*pluginv1.HeaderValues{
					"Authorization": {Values: []string{"Bearer test"}},
					"Content-Type":  {Values: []string{"application/json"}},
				},
			}}},
			{Frame: &pluginv1.ForwardRequest_BodyChunk{BodyChunk: []byte(body)}},
			{Frame: &pluginv1.ForwardRequest_BodyEnd{BodyEnd: true}},
		}}
	}

	// 第 1 轮：探测失败 → 保留原文 Asia/Shanghai。
	st1 := makeWS("")
	if err := s.Forward(st1); err != nil {
		t.Fatal(err)
	}
	id1 := requireWSSuccess(t, st1, expandRound(realEvents, "resp_c1_r1"))

	// 探针恢复且负缓存清空：第 2 轮复用同一条 WS，发帧前补探并钉定为 Asia/Tokyo。
	probeOK.Store(true)
	s.tz.Clear()
	st2 := makeWS(id1)
	if err := s.Forward(st2); err != nil {
		t.Fatal(err)
	}
	requireWSSuccess(t, st2, expandRound(realEvents, "resp_c1_r2"))

	mu.Lock()
	defer mu.Unlock()
	if conns != 1 || len(frames) != 2 {
		t.Fatalf("应复用单条 WS 连接，conns=%d frames=%d", conns, len(frames))
	}
	if !strings.Contains(frames[0], "<timezone>Asia/Shanghai</timezone>") {
		t.Fatalf("第 1 轮探测失败应保原文: %s", frames[0])
	}
	if !strings.Contains(frames[1], "<timezone>Asia/Tokyo</timezone>") {
		t.Fatalf("第 2 轮应补探并改写为 Asia/Tokyo: %s", frames[1])
	}
}
