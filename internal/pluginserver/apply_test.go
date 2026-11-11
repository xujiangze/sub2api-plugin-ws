// 宿主保存与测试配置都会调用 ApplyConfig：进行中的 WS 响应必须完整结束，
// ApplyConfig 不能等关闭握手；之后按拨号设置是否变化复用或重建连接。
package pluginserver

import (
	"context"
	"fmt"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	"github.com/coder/websocket"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
)

// syncStream 允许 Forward 在后台运行时观察响应是否已开始。
type syncStream struct {
	scriptedStream
	mu      sync.Mutex
	started chan struct{}
	once    sync.Once
}

func (s *syncStream) Send(r *pluginv1.ForwardResponse) error {
	s.mu.Lock()
	s.sent = append(s.sent, r)
	s.mu.Unlock()
	if len(r.GetBodyChunk()) > 0 {
		s.once.Do(func() { close(s.started) })
	}
	return nil
}

// newHeldUpstream 每读到一条 response.create 回放一轮 realEvents；第一条
// 连接的首轮在 delta 之后停住且不再读取，直到 hold 关闭——既模拟长时间
// 生成，也让发给它的关闭帧得不到回应。
func newHeldUpstream(t *testing.T, hold <-chan struct{}) *httptest.Server {
	t.Helper()
	var mu sync.Mutex
	var conns int
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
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
			if _, _, err := c.Read(ctx); err != nil {
				return
			}
			for i, ev := range expandRound(realEvents, fmt.Sprintf("resp_c%d_r%d", connNo, round)) {
				if connNo == 1 && round == 1 && i == 4 {
					<-hold
				}
				if err := c.Write(ctx, websocket.MessageText, []byte(ev)); err != nil {
					return
				}
			}
		}
	}))
	t.Cleanup(srv.Close)
	return srv
}

func TestApplyConfigKeepsActiveWebSocketStream(t *testing.T) {
	for _, tc := range []struct {
		name   string
		config string
		next   string // ApplyConfig 后下一次请求的 response ID：复用连接 1 或新拨连接 2
	}{
		{"same config", `{}`, "resp_c1_r2"},
		{"non-dial settings", `{"event_read_timeout_seconds":600,"websocket_scope":"allowlist","websocket_accounts":[8]}`, "resp_c1_r2"},
		{"dial settings", `{"extra_headers":{"X-Test":"1"}}`, "resp_c2_r1"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			hold := make(chan struct{})
			release := sync.OnceFunc(func() { close(hold) })
			t.Cleanup(release)
			up := newHeldUpstream(t, hold)
			s := New()

			st := &syncStream{scriptedStream: *newResponsesRequest(up.URL, ""), started: make(chan struct{})}
			done := make(chan error, 1)
			go func() { done <- s.Forward(st) }()
			select {
			case <-st.started:
			case <-time.After(5 * time.Second):
				t.Fatal("WS response did not start")
			}

			began := time.Now()
			resp, err := s.ApplyConfig(context.Background(), &pluginv1.ApplyConfigRequest{ConfigJson: []byte(tc.config)})
			if err != nil || !resp.GetApplied() {
				t.Fatalf("ApplyConfig: %v, %v", resp, err)
			}
			if elapsed := time.Since(began); elapsed > time.Second {
				t.Fatalf("ApplyConfig blocked for %s", elapsed)
			}

			release()
			select {
			case err := <-done:
				if err != nil {
					t.Fatalf("Forward: %v", err)
				}
			case <-time.After(5 * time.Second):
				t.Fatal("Forward did not finish after the upstream resumed")
			}
			requireWSSuccess(t, &st.scriptedStream, expandRound(realEvents, "resp_c1_r1"))

			next := newResponsesRequest(up.URL, "")
			if err := s.Forward(next); err != nil {
				t.Fatalf("Forward: %v", err)
			}
			if id := requireWSSuccess(t, next, expandRound(realEvents, tc.next)); id != tc.next {
				t.Fatalf("next request got %q, want %q", id, tc.next)
			}
		})
	}
}
