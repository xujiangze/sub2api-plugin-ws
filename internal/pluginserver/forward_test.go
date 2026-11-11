// Forward 全链路测试：本地假上游（coder/websocket）按真实形态回放 Responses
// 事件，驱动 Server.Forward 走 WS 主路径（真实 wsbridge / transport 池）。
package pluginserver

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

// realEvents 是一轮真实形态的上游事件：response 是对象，response ID 位于
// response.id（不是顶层字符串）。{{ID}} 由假上游按「连接 × 轮次」替换。
var realEvents = []string{
	`{"type":"response.created","sequence_number":0,"response":{"id":"{{ID}}","object":"response","status":"in_progress","model":"gpt-6.1-sol","output":[],"usage":null}}`,
	`{"type":"response.in_progress","sequence_number":1,"response":{"id":"{{ID}}","object":"response","status":"in_progress","output":[]}}`,
	`{"type":"response.output_item.added","sequence_number":2,"output_index":0,"item":{"id":"msg_1","type":"message","status":"in_progress","role":"assistant","content":[]}}`,
	`{"type":"response.output_text.delta","sequence_number":3,"item_id":"msg_1","output_index":0,"content_index":0,"delta":"你好"}`,
	`{"type":"response.output_text.done","sequence_number":4,"item_id":"msg_1","output_index":0,"content_index":0,"text":"你好"}`,
	`{"type":"response.completed","sequence_number":5,"response":{"id":"{{ID}}","object":"response","status":"completed","output":[{"id":"msg_1","type":"message","role":"assistant","content":[{"type":"output_text","text":"你好"}]}],"usage":{"input_tokens":3,"output_tokens":2,"total_tokens":5}}}`,
}

// preambleEvent 模拟线上 response.created 之前的那条消息：线上报错码是
// PLUGIN_WS_STREAM（Start 帧已发出），说明首条消息带 type、不含 response
// 对象并解析成功。具体类型未知，此处为占位。
const preambleEvent = `{"type":"example.preamble","note":"no response object"}`

type upstreamCall struct {
	conn   int
	prevID string
}

// fakeUpstream 每读到一条 response.create 就回放一轮 realEvents。
// barrier > 0 时，各连接的首轮回放要等到已接入 barrier 条连接，
// 以便构造「多条连接同时存在」的场景。
type fakeUpstream struct {
	srv      *httptest.Server
	preamble bool
	barrier  int
	ready    chan struct{}

	mu    sync.Mutex
	conns []*websocket.Conn
	calls []upstreamCall
}

func newFakeUpstream(t *testing.T, preamble bool, barrier int) *fakeUpstream {
	t.Helper()
	u := &fakeUpstream{preamble: preamble, barrier: barrier, ready: make(chan struct{})}
	u.srv = httptest.NewServer(http.HandlerFunc(u.handle))
	t.Cleanup(func() {
		u.mu.Lock()
		for _, c := range u.conns {
			c.CloseNow()
		}
		u.mu.Unlock()
		u.srv.Close()
	})
	return u
}

func (u *fakeUpstream) handle(w http.ResponseWriter, r *http.Request) {
	c, err := websocket.Accept(w, r, nil)
	if err != nil {
		return // 非升级请求（HTTP 回退）直接失败
	}
	u.mu.Lock()
	u.conns = append(u.conns, c)
	connNo := len(u.conns)
	if connNo == u.barrier {
		close(u.ready)
	}
	u.mu.Unlock()

	ctx := context.Background()
	for round := 1; ; round++ {
		_, msg, err := c.Read(ctx)
		if err != nil {
			return
		}
		var req struct {
			PreviousResponseID string `json:"previous_response_id"`
		}
		_ = json.Unmarshal(msg, &req)
		u.mu.Lock()
		u.calls = append(u.calls, upstreamCall{conn: connNo, prevID: req.PreviousResponseID})
		u.mu.Unlock()

		if round == 1 && u.barrier > 0 {
			select {
			case <-u.ready:
			case <-time.After(10 * time.Second):
				return
			}
		}
		id := fmt.Sprintf("resp_c%d_r%d", connNo, round)
		for _, ev := range u.round() {
			if err := c.Write(ctx, websocket.MessageText, []byte(strings.ReplaceAll(ev, "{{ID}}", id))); err != nil {
				return
			}
		}
	}
}

func (u *fakeUpstream) round() []string {
	if u.preamble {
		return append([]string{preambleEvent}, realEvents...)
	}
	return realEvents
}

func (u *fakeUpstream) snapshot() (conns int, calls []upstreamCall) {
	u.mu.Lock()
	defer u.mu.Unlock()
	return len(u.conns), append([]upstreamCall(nil), u.calls...)
}

// scriptedStream 在 fakeForwardStream 基础上按脚本回放宿主请求帧。
type scriptedStream struct {
	fakeForwardStream
	recv []*pluginv1.ForwardRequest
}

func (s *scriptedStream) Recv() (*pluginv1.ForwardRequest, error) {
	if len(s.recv) == 0 {
		return nil, io.EOF
	}
	r := s.recv[0]
	s.recv = s.recv[1:]
	return r, nil
}

func newResponsesRequest(url, prevID string) *scriptedStream {
	body := `{"model":"gpt-6.1-sol","stream":true,"store":false,"input":[{"role":"user","content":"hi"}]}`
	if prevID != "" {
		body = `{"model":"gpt-6.1-sol","stream":true,"store":false,"previous_response_id":"` + prevID + `","input":[{"role":"user","content":"again"}]}`
	}
	return &scriptedStream{recv: []*pluginv1.ForwardRequest{
		{Frame: &pluginv1.ForwardRequest_Start{Start: &pluginv1.ForwardRequestStart{
			Method:        "POST",
			Url:           url + "/backend-api/codex/responses",
			Platform:      "openai",
			AccountType:   "oauth",
			AccountId:     8,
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

// requireWSSuccess 断言一次 Forward 经 WS 主路径完整成功：Start 200、
// 传输标记为 websocket-v2（未静默回退 HTTP）、无错误帧、有 End 帧，
// 且下发的 SSE data 帧与上游事件逐条一致。返回终态事件里的 response.id。
func requireWSSuccess(t *testing.T, st *scriptedStream, want []string) string {
	t.Helper()
	var start *pluginv1.ForwardResponseStart
	var ended bool
	for _, r := range st.sent {
		if e := r.GetError(); e != nil {
			t.Fatalf("不应出现错误帧: code=%s msg=%s", e.GetCode(), e.GetMessage())
		}
		if s := r.GetStart(); s != nil {
			start = s
		}
		if r.GetEnd() != nil {
			ended = true
		}
	}
	if start == nil || start.GetStatusCode() != http.StatusOK {
		t.Fatalf("期望 Start 200，得到 %+v", start)
	}
	if got := start.GetHeaders()["X-Sub2api-Upstream-Transport"].GetValues(); !slices.Equal(got, []string{"websocket-v2"}) {
		t.Fatalf("响应必须走 WS 主路径，得到传输标记 %v", got)
	}
	if !ended {
		t.Fatal("缺少 End 帧")
	}
	frames := sseDataFrames(t, &st.fakeForwardStream)
	if len(frames) != len(want) {
		t.Fatalf("期望 %d 个 SSE 帧，得到 %d: %v", len(want), len(frames), frames)
	}
	var id string
	for i := range want {
		if frames[i] != want[i] {
			t.Fatalf("第 %d 帧不一致:\n want %s\n  got %s", i, want[i], frames[i])
		}
		var ev struct {
			Response struct {
				ID string `json:"id"`
			} `json:"response"`
		}
		if json.Unmarshal([]byte(frames[i]), &ev) == nil && ev.Response.ID != "" {
			id = ev.Response.ID
		}
	}
	return id
}

func expandRound(events []string, id string) []string {
	out := make([]string, len(events))
	for i, ev := range events {
		out[i] = strings.ReplaceAll(ev, "{{ID}}", id)
	}
	return out
}

// 回归（线上 PLUGIN_WS_STREAM「上游 WebSocket 事件不是有效 JSON」）：
// 真实事件的 response 是对象。曾经把它当字符串解码，导致每条 WS 流在
// response.created 处失败——有前置消息时中途断流，无前置消息时静默回退 HTTP。
func TestForwardWebSocketRealEventShapes(t *testing.T) {
	for _, tc := range []struct {
		name     string
		preamble bool
	}{
		{"首条即 response.created", false},
		{"前置消息后接 response.created（线上形态）", true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			up := newFakeUpstream(t, tc.preamble, 0)
			s := New()
			st := newResponsesRequest(up.srv.URL, "")
			if err := s.Forward(st); err != nil {
				t.Fatalf("Forward: %v", err)
			}
			want := expandRound(up.round(), "resp_c1_r1")
			if id := requireWSSuccess(t, st, want); id != "resp_c1_r1" {
				t.Fatalf("期望从 response.id 取到 resp_c1_r1，得到 %q", id)
			}
		})
	}
}

// 续聊必须路由回创建上一个 response 的那条连接（上游会话状态是连接本地的）。
// 粘性 key 取自 response.id；两条空闲连接并存时，按 previous_response_id
// 选中的必须是对应连接，而不是最近归还（MRU）的那条。
func TestForwardWebSocketStickyRouting(t *testing.T) {
	up := newFakeUpstream(t, false, 2)
	s := New()

	ids := make([]string, 2)
	var wg sync.WaitGroup
	for i := range ids {
		wg.Add(1)
		go func() {
			defer wg.Done()
			st := newResponsesRequest(up.srv.URL, "")
			if err := s.Forward(st); err != nil {
				t.Errorf("Forward: %v", err)
				return
			}
			for _, r := range st.sent {
				if e := r.GetError(); e != nil {
					t.Errorf("首轮不应出现错误帧: %s %s", e.GetCode(), e.GetMessage())
					return
				}
			}
			frames := sseDataFrames(t, &st.fakeForwardStream)
			var ev struct {
				Response struct {
					ID string `json:"id"`
				} `json:"response"`
			}
			if len(frames) > 0 && json.Unmarshal([]byte(frames[len(frames)-1]), &ev) == nil {
				ids[i] = ev.Response.ID
			}
		}()
	}
	wg.Wait()
	if t.Failed() {
		return
	}
	slices.Sort(ids)
	if !slices.Equal(ids, []string{"resp_c1_r1", "resp_c2_r1"}) {
		t.Fatalf("首轮应在两条连接上各完成一次，得到 %v", ids)
	}

	for _, prev := range []string{"resp_c1_r1", "resp_c2_r1"} {
		st := newResponsesRequest(up.srv.URL, prev)
		if err := s.Forward(st); err != nil {
			t.Fatalf("Forward(%s): %v", prev, err)
		}
		requireWSSuccess(t, st, expandRound(realEvents, strings.Replace(prev, "_r1", "_r2", 1)))
	}

	conns, calls := up.snapshot()
	if conns != 2 {
		t.Fatalf("续聊应复用已有连接，不应新拨号；上游共接入 %d 条连接", conns)
	}
	for _, c := range calls {
		if c.prevID == "" {
			continue
		}
		if want := fmt.Sprintf("resp_c%d_r1", c.conn); c.prevID != want {
			t.Errorf("previous_response_id=%s 被路由到连接 %d（期望携带 %s）", c.prevID, c.conn, want)
		}
	}
}
