package timezone

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"net/url"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestCatalogCompletenessAndValidation(t *testing.T) {
	opts := Options()
	if len(opts) != 463 {
		t.Fatalf("IANA 目录期望 463 项，得到 %d", len(opts))
	}
	if !sort.StringsAreSorted(opts) {
		t.Fatal("IANA 目录未按字典序排列")
	}
	if !IsAllowed(DefaultFixedTimezone) {
		t.Fatalf("默认时区 %q 应合法", DefaultFixedTimezone)
	}
	for _, name := range opts {
		if !IsAllowed(name) {
			t.Fatalf("目录项 %q 无法通过 IsAllowed 校验", name)
		}
	}
	for _, bad := range []string{"", "Invalid/Zone", " Asia/Tokyo", "Asia/Tokyo ", "UTC+8"} {
		if IsAllowed(bad) {
			t.Errorf("非法时区 %q 不应通过校验", bad)
		}
	}
}

func TestRewriteEnvironmentValidCases(t *testing.T) {
	cases := map[string]string{
		"historical date":           "<environment_context><current_date>2001-01-01</current_date><timezone>Asia/Shanghai</timezone></environment_context>",
		"unavailable date":          `<environment_context><current_date status="unavailable" /><timezone>Asia/Shanghai</timezone></environment_context>`,
		"closing tag whitespace":    "<environment_context><current_date>2001-01-01</current_date \t><timezone>Asia/Shanghai</timezone \r\n></environment_context  >",
		"timezone only delta":       "<environment_context><timezone>Asia/Shanghai</timezone></environment_context>",
		"opaque unescaped fields":   "<environment_context>\n<subagents>agent & colleague <unnamed</subagents>\n<network enabled=\"true\"><allowed>a&b.example,<example</allowed></network>\n<timezone>Asia/Shanghai</timezone>\n<cwd>/workspace/a&b<c</cwd>\n</environment_context>",
		"attributes and whitespace": "\n <environment_context version=\"test\">\r\n  <timezone source='client > clock'>\n \tAsia/Shanghai\u00a0\n</timezone>\n</environment_context> \t",
		"opaque nested fields":      "<environment_context><filesystem><workspace_roots><root>/workspace</root></workspace_roots></filesystem><timezone>Asia/Shanghai</timezone></environment_context>",
	}
	for name, text := range cases {
		t.Run(name, func(t *testing.T) {
			out, prev, reason := RewriteEnvironment(text, "America/New_York")
			if reason != "replaced" || prev != "Asia/Shanghai" {
				t.Fatalf("got reason=%q prev=%q", reason, prev)
			}
			want := strings.Replace(text, "Asia/Shanghai", "America/New_York", 1)
			if out != want {
				t.Fatalf("rewrite mismatch:\n got %q\nwant %q", out, want)
			}
			again, _, reason2 := RewriteEnvironment(out, "America/New_York")
			if reason2 != "already_target" || again != out {
				t.Fatalf("idempotence failed: reason=%q out=%q", reason2, again)
			}
		})
	}
}

func TestRewriteEnvironmentAmbiguousOrQuotedUntouched(t *testing.T) {
	cases := map[string]string{
		"ordinary prose":                    "Timezone: Asia/Shanghai, date: 2001-01-01",
		"inline example":                    "Example: <environment_context><timezone>Asia/Shanghai</timezone></environment_context>",
		"code fence":                        "```xml\n<environment_context><timezone>Asia/Shanghai</timezone></environment_context>\n```",
		"quoted block":                      "> <environment_context><timezone>Asia/Shanghai</timezone></environment_context>",
		"memory history prose":              "Earlier environment:\n<environment_context><timezone>Asia/Shanghai</timezone></environment_context>",
		"missing timezone":                  "<environment_context><current_date>2001-01-01</current_date></environment_context>",
		"empty timezone":                    "<environment_context><timezone> \n </timezone></environment_context>",
		"self closing timezone":             "<environment_context><timezone /></environment_context>",
		"duplicate timezone":                "<environment_context><timezone>Asia/Shanghai</timezone><timezone>Asia/Tokyo</timezone></environment_context>",
		"timezone followed by self closing": "<environment_context><timezone>Asia/Shanghai</timezone><timezone /></environment_context>",
		"timezone with nested tag":          "<environment_context><timezone><value>Asia/Shanghai</value></timezone></environment_context>",
		"nested timezone":                   "<environment_context><example><timezone>Asia/Shanghai</timezone></example></environment_context>",
		"incomplete timezone":               "<environment_context><timezone>Asia/Shanghai</environment_context>",
		"missing root close":                "<environment_context><timezone>Asia/Shanghai</timezone>",
		"self closing root":                 "<environment_context/>",
		"nested root":                       "<environment_context><environment_context><timezone>Asia/Shanghai</timezone></environment_context></environment_context>",
		"two roots":                         "<environment_context><timezone>Asia/Shanghai</timezone></environment_context><environment_context><timezone>Asia/Tokyo</timezone></environment_context>",
		"unclear field boundary":            "<environment_context><timezone>Asia/Shanghai</timezone> some prose </environment_context>",
		"wrong opaque field close":          "<environment_context><timezone>Asia/Shanghai</timezone><network>domain&name</wrong></environment_context>",
	}
	for name, text := range cases {
		t.Run(name, func(t *testing.T) {
			out, _, reason := RewriteEnvironment(text, "America/New_York")
			if reason == "replaced" || out != text {
				t.Fatalf("不应改写 %s: reason=%q out=%q", name, reason, out)
			}
		})
	}
}

func TestRewriteHeadersConservative(t *testing.T) {
	h := http.Header{
		"X-Timezone":          {"Asia/Shanghai"},
		"Oai-Client-Timezone": {"Asia/Shanghai"},
		"Accept-Language":     {"zh-CN"},
	}
	if !HasTimezoneHeader(h) {
		t.Fatal("应检测到时区头")
	}
	if !RewriteHeaders(h, "America/Los_Angeles") {
		t.Fatal("应报告已改写")
	}
	if h.Get("X-Timezone") != "America/Los_Angeles" || h.Get("Oai-Client-Timezone") != "America/Los_Angeles" {
		t.Fatalf("已有时区头未替换: %v", h)
	}
	if _, exists := h["X-Openai-Timezone"]; exists {
		t.Fatal("绝不能主动新增缺失的 X-Openai-Timezone")
	}
	if h.Get("Accept-Language") != "zh-CN" {
		t.Fatal("不应改动 Accept-Language")
	}

	empty := http.Header{"Authorization": {"Bearer x"}}
	if HasTimezoneHeader(empty) || RewriteHeaders(empty, "America/Los_Angeles") {
		t.Fatal("无时区头时不应改写")
	}
}

func TestRewriteBodyPreservesDateNumbersAndOnlyRewritesTargets(t *testing.T) {
	raw := []byte(`{
  "model": "gpt-5",
  "sequence": 9007199254740992,
  "input": [
    {"role": "assistant", "content": "<environment_context><timezone>Asia/Shanghai</timezone></environment_context>"},
    {"role": "user", "content": "<environment_context><current_date>2026-11-20</current_date><timezone>Asia/Shanghai</timezone></environment_context>"},
    {"role": "user", "content": [
      {"type": "input_text", "text": "<environment_context>\n<cwd>/app</cwd>\n<timezone>Asia/Shanghai</timezone>\n</environment_context>"},
      {"type": "input_text", "text": "Keep Asia/Shanghai in ordinary text"}
    ]}
  ],
  "tools": [
    {"type": "web_search_preview", "user_location": {"country": "US", "timezone": "Asia/Shanghai"}},
    {"type": "web_search", "user_location": {"country": "JP"}},
    {"type": "function", "name": "f", "user_location": {"timezone": "Asia/Shanghai"}}
  ]
}`)
	if !HasBodyTimezoneTarget(raw) {
		t.Fatal("应识别出请求体存在可改写时区目标")
	}
	out, changed := RewriteBody(raw, "America/Los_Angeles")
	if !changed {
		t.Fatal("期望发生改写")
	}
	// 不得转义尖括号，且不得破坏大整数精度。
	if bytes.Contains(out, []byte(`\u003c`)) {
		t.Fatalf("不应 HTML 转义尖括号: %s", out)
	}
	if !bytes.Contains(out, []byte(`9007199254740992`)) {
		t.Fatalf("大整数精度丢失: %s", out)
	}

	var parsed struct {
		Input []struct {
			Role    string          `json:"role"`
			Content json.RawMessage `json:"content"`
		} `json:"input"`
		Tools []struct {
			Type         string         `json:"type"`
			UserLocation map[string]any `json:"user_location"`
		} `json:"tools"`
	}
	if err := json.Unmarshal(out, &parsed); err != nil {
		t.Fatalf("unmarshal rewritten: %v", err)
	}
	// assistant 角色不改写
	if !strings.Contains(string(parsed.Input[0].Content), "Asia/Shanghai") {
		t.Fatalf("assistant 消息不应被改写: %s", parsed.Input[0].Content)
	}
	// user 字符串 content：只改 timezone，保留 current_date
	if !strings.Contains(string(parsed.Input[1].Content), "<current_date>2026-11-20</current_date><timezone>America/Los_Angeles</timezone>") {
		t.Fatalf("user 字符串块改写异常: %s", parsed.Input[1].Content)
	}
	// user content[]：改块 0，不改块 1 普通对话
	var parts []struct {
		Text string `json:"text"`
	}
	if err := json.Unmarshal(parsed.Input[2].Content, &parts); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(parts[0].Text, "<timezone>America/Los_Angeles</timezone>") {
		t.Fatalf("input_text 块未改写: %q", parts[0].Text)
	}
	if parts[1].Text != "Keep Asia/Shanghai in ordinary text" {
		t.Fatalf("普通文本不应被改写: %q", parts[1].Text)
	}
	// tools：改 web_search_preview 已有的 timezone；不给缺失 timezone 的 web_search 新增；不改 function
	if parsed.Tools[0].UserLocation["timezone"] != "America/Los_Angeles" {
		t.Fatalf("web_search_preview timezone 未改写: %+v", parsed.Tools[0].UserLocation)
	}
	if _, exists := parsed.Tools[1].UserLocation["timezone"]; exists {
		t.Fatalf("不应给缺失 timezone 的 web_search 新增字段: %+v", parsed.Tools[1].UserLocation)
	}
	if parsed.Tools[2].UserLocation["timezone"] != "Asia/Shanghai" {
		t.Fatalf("非 web_search 工具不应改写: %+v", parsed.Tools[2].UserLocation)
	}

	// 普通对话/仅含引用的请求体，HasBodyTimezoneTarget 应返回 false 且 RewriteBody 原样返回。
	plain := []byte(`{"input":[{"role":"user","content":"Explain <environment_context><timezone>Asia/Shanghai</timezone></environment_context>"}]}`)
	if HasBodyTimezoneTarget(plain) {
		t.Fatal("普通引用文本不应触发时区目标检测")
	}
	outPlain, changedPlain := RewriteBody(plain, "America/Los_Angeles")
	if changedPlain || !bytes.Equal(outPlain, plain) {
		t.Fatal("无改写目标时应原样返回")
	}
}

func TestParseProbeTimezoneFormats(t *testing.T) {
	valid := []struct {
		name string
		body string
		want string
	}{
		{"ip-api", `{"status":"success","query":"1.1.1.1","timezone":"America/Los_Angeles"}`, "America/Los_Angeles"},
		{"ipwho.is", `{"success":true,"ip":"8.8.8.8","timezone":{"id":"Asia/Tokyo","utc":"+09:00"}}`, "Asia/Tokyo"},
		{"minimal custom", `{"timezone":"Europe/London"}`, "Europe/London"},
		{"time_zone object", `{"ip":"2001:db8::1","time_zone":{"name":"Asia/Singapore"}}`, "Asia/Singapore"},
	}
	for _, tc := range valid {
		t.Run(tc.name, func(t *testing.T) {
			got, err := parseProbeTimezone([]byte(tc.body))
			if err != nil || got != tc.want {
				t.Fatalf("got (%q, %v), want %q", got, err, tc.want)
			}
		})
	}

	invalid := []string{
		`<html>captive portal</html>`,
		`{"status":"fail","message":"reserved range","timezone":"Asia/Tokyo"}`,
		`{"success":false,"timezone":{"id":"Asia/Tokyo"}}`,
		`{"ip":"not-an-ip","timezone":"Asia/Tokyo"}`,
		`{"ip":"1.1.1.1","timezone":"Mars/Olympus"}`,
		`{"ip":"1.1.1.1"}`,
	}
	for _, body := range invalid {
		if tz, err := parseProbeTimezone([]byte(body)); err == nil {
			t.Errorf("异常响应 %s 不应解析出时区 %q", body, tz)
		}
	}
}

func TestProberFallbackCacheSingleflightAndCallerCancel(t *testing.T) {
	// 第一个探针返回 fail，第二个返回 ipwho.is 格式合法时区。
	var hits1, hits2 atomic.Int32
	srv1 := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		hits1.Add(1)
		_, _ = w.Write([]byte(`{"status":"fail"}`))
	}))
	defer srv1.Close()

	gate := make(chan struct{})
	srv2 := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		hits2.Add(1)
		<-gate
		_, _ = w.Write([]byte(`{"success":true,"ip":"1.2.3.4","timezone":{"id":"America/New_York"}}`))
	}))
	defer srv2.Close()

	now := time.Date(2026, 11, 20, 12, 0, 0, 0, time.UTC)
	var nowMu sync.Mutex
	p := NewProber()
	p.now = func() time.Time {
		nowMu.Lock()
		defer nowMu.Unlock()
		return now
	}
	urls := []string{srv1.URL, srv2.URL}

	// 并发两次请求：第一个调用方提前取消，第二个应仍通过共享探测拿到结果，且只探测一次。
	ctx1, cancel1 := context.WithCancel(context.Background())
	res1 := make(chan string, 1)
	res2 := make(chan string, 1)
	go func() { res1 <- p.Resolve(ctx1, nil, urls) }()
	go func() { res2 <- p.Resolve(context.Background(), nil, urls) }()

	deadline := time.Now().Add(2 * time.Second)
	for hits2.Load() == 0 && time.Now().Before(deadline) {
		time.Sleep(5 * time.Millisecond)
	}
	cancel1()
	if got := <-res1; got != "" {
		t.Fatalf("取消的调用方应立即返回空串，得到 %q", got)
	}
	close(gate)
	if got := <-res2; got != "America/New_York" {
		t.Fatalf("另一等待方应拿到共享探测结果，得到 %q", got)
	}
	if hits1.Load() != 1 || hits2.Load() != 1 {
		t.Fatalf("singleflight 应合并探测，hits=(%d,%d)", hits1.Load(), hits2.Load())
	}

	// 60s 内命中缓存不重复探测。
	if got := p.Resolve(context.Background(), nil, urls); got != "America/New_York" {
		t.Fatalf("缓存命中异常: %q", got)
	}
	if hits2.Load() != 1 {
		t.Fatalf("缓存期内不应再次探测，hits2=%d", hits2.Load())
	}

	// 超过 60s 后重新探测。
	nowMu.Lock()
	now = now.Add(61 * time.Second)
	nowMu.Unlock()
	if got := p.Resolve(context.Background(), nil, urls); got != "America/New_York" {
		t.Fatalf("缓存过期重探异常: %q", got)
	}
	if hits2.Load() != 2 {
		t.Fatalf("缓存过期后应重探，hits2=%d", hits2.Load())
	}
}

func TestProberNegativeCacheAndRotatingProxyKeys(t *testing.T) {
	var hits atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		hits.Add(1)
		w.WriteHeader(http.StatusTooManyRequests)
	}))
	defer srv.Close()

	now := time.Date(2026, 11, 20, 12, 0, 0, 0, time.UTC)
	p := NewProber()
	p.now = func() time.Time { return now }

	if got := p.Resolve(context.Background(), nil, []string{srv.URL}); got != "" {
		t.Fatalf("429 应返回空串，得到 %q", got)
	}
	// 15s 负缓存期内不重探。
	if got := p.Resolve(context.Background(), nil, []string{srv.URL}); got != "" {
		t.Fatalf("负缓存期应返回空串，得到 %q", got)
	}
	if hits.Load() != 1 {
		t.Fatalf("15s 负缓存期内不应重复探测，hits=%d", hits.Load())
	}
	now = now.Add(16 * time.Second)
	_ = p.Resolve(context.Background(), nil, []string{srv.URL})
	if hits.Load() != 2 {
		t.Fatalf("15s 负缓存过期后应重新探测，hits=%d", hits.Load())
	}

	// 同主机不同账密的轮换代理必须使用不同缓存键。
	u1, _ := url.Parse("http://session-a:pw@127.0.0.1:8080")
	u2, _ := url.Parse("http://session-b:pw@127.0.0.1:8080")
	if cacheKey(u1, DefaultProbeURLs) == cacheKey(u2, DefaultProbeURLs) {
		t.Fatal("不同账密的轮换代理不得共享同一缓存键")
	}
}

func TestProberSlowFirstSourceFallsBackWithinBudget(t *testing.T) {
	slow := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		select {
		case <-r.Context().Done():
		case <-time.After(5 * time.Second):
		}
	}))
	defer slow.Close()

	fast := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(`{"timezone":"Asia/Tokyo"}`))
	}))
	defer fast.Close()

	p := NewProber()
	p.probeTimeout = 600 * time.Millisecond
	tz, err := p.ProbeDirect(context.Background(), nil, []string{slow.URL, fast.URL})
	if err != nil || tz != "Asia/Tokyo" {
		t.Fatalf("慢探针应切到备用源拿到 Asia/Tokyo，got (%q, %v)", tz, err)
	}
}

func TestProberRoutesThroughHTTPProxy(t *testing.T) {
	var proxiedTarget string
	proxySrv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		proxiedTarget = r.URL.String()
		_, _ = w.Write([]byte(`{"status":"success","query":"203.0.113.10","timezone":"Europe/Berlin"}`))
	}))
	defer proxySrv.Close()

	proxyURL, err := url.Parse(proxySrv.URL)
	if err != nil {
		t.Fatal(err)
	}
	p := NewProber()
	tz := p.Resolve(context.Background(), proxyURL, []string{"http://probe.example.invalid/json"})
	if tz != "Europe/Berlin" {
		t.Fatalf("经 HTTP 代理探测失败，got %q", tz)
	}
	if proxiedTarget != "http://probe.example.invalid/json" {
		t.Fatalf("代理收到的目标 URL 异常: %q", proxiedTarget)
	}
}
