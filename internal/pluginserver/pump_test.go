// pumpWSEvents / nextEvent / readFirstEvent / sendSSEEvent 的行为测试。
// fakeForwardStream 捕获插件发出的每一帧，fakeLease 按脚本回放上游 WS 消息。
package pluginserver

import (
	"bytes"
	"context"
	"errors"
	"strings"
	"testing"

	"google.golang.org/grpc/metadata"

	pluginv1 "github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/pkg/pluginapi/v1"
	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

// fakeLease 按顺序回放 Read 结果；记录 Release/MarkBroken 调用。
type fakeLease struct {
	msgs     [][]byte
	readErr  error
	released string
	broken   bool
}

func (f *fakeLease) Write(ctx context.Context, data []byte) error { return nil }

func (f *fakeLease) Read(ctx context.Context) ([]byte, error) {
	if f.readErr != nil {
		return nil, f.readErr
	}
	if len(f.msgs) == 0 {
		return nil, errors.New("上游连接关闭")
	}
	m := f.msgs[0]
	f.msgs = f.msgs[1:]
	return m, nil
}

func (f *fakeLease) Release(sticky string) { f.released = sticky }
func (f *fakeLease) MarkBroken()           { f.broken = true }

// fakeForwardStream 实现 pluginv1.TransportPlugin_ForwardServer，仅记录 Send。
type fakeForwardStream struct {
	sent []*pluginv1.ForwardResponse
}

func (f *fakeForwardStream) Send(r *pluginv1.ForwardResponse) error {
	f.sent = append(f.sent, r)
	return nil
}
func (f *fakeForwardStream) Recv() (*pluginv1.ForwardRequest, error) {
	return nil, errors.New("unused")
}
func (f *fakeForwardStream) Context() context.Context  { return context.Background() }
func (f *fakeForwardStream) SetHeader(metadata.MD) error { return nil }
func (f *fakeForwardStream) SendHeader(metadata.MD) error { return nil }
func (f *fakeForwardStream) SetTrailer(metadata.MD)       {}
func (f *fakeForwardStream) RecvMsg(interface{}) error    { return errors.New("unused") }
func (f *fakeForwardStream) SendMsg(interface{}) error    { return errors.New("unused") }

// sseDataFrames 拼接所有 BodyChunk 后按 SSE 帧切出 data 负载。
func sseDataFrames(t *testing.T, s *fakeForwardStream) []string {
	t.Helper()
	var buf bytes.Buffer
	for _, r := range s.sent {
		if c := r.GetBodyChunk(); len(c) > 0 {
			buf.Write(c)
		}
	}
	var frames []string
	for _, part := range strings.Split(buf.String(), "\n\n") {
		if v, ok := strings.CutPrefix(part, "data: "); ok {
			frames = append(frames, v)
		}
	}
	return frames
}

// 真实上游事件形态：response 是对象，response ID 位于 response.id。
const (
	evCreated   = `{"type":"response.created","sequence_number":0,"response":{"id":"resp_1","object":"response","status":"in_progress","output":[]}}`
	evDelta     = `{"type":"response.output_text.delta","sequence_number":1,"item_id":"msg_1","output_index":0,"content_index":0,"delta":"a"}`
	evCompleted = `{"type":"response.completed","sequence_number":2,"response":{"id":"resp_1","object":"response","status":"completed","output":[]}}`
)

func pumpWith(t *testing.T, msgs []string) (terminal string, frames []string, lease *fakeLease, lastID string) {
	t.Helper()
	lease = &fakeLease{}
	for _, m := range msgs {
		lease.msgs = append(lease.msgs, []byte(m))
	}
	stream := &fakeForwardStream{}
	var pending [][]byte
	doc, typ, respID, err := readFirstEvent(lease, context.Background(), &pending)
	if err != nil {
		t.Fatalf("readFirstEvent: %v", err)
	}
	var total int64
	terminal, lastID, pumpErr := pumpWSEvents(stream, lease, pluginconfig.Default(), doc, typ, respID, &pending, &total)
	if pumpErr != nil && terminal != "" {
		t.Fatalf("pumpWSEvents 不应同时返回终态与错误: %v", pumpErr)
	}
	return terminal, sseDataFrames(t, stream), lease, lastID
}

func TestPumpNormalFlow(t *testing.T) {
	terminal, frames, lease, lastID := pumpWith(t, []string{evCreated, evDelta, evCompleted})

	if terminal != "response.completed" {
		t.Fatalf("期望终态 response.completed，得到 %q", terminal)
	}
	if len(frames) != 3 {
		t.Fatalf("期望 3 个 SSE 帧，得到 %d: %v", len(frames), frames)
	}
	// 粘性 key 必须取自 response.id，否则续聊无法路由回原连接。
	if lastID != "resp_1" {
		t.Errorf("期望粘性 response ID resp_1，得到 %q", lastID)
	}
	// 连接去留由 forwardWebSocket 决定；pump 层只要求正常终态不被标记损坏。
	if lease.broken {
		t.Error("正常完成不应 MarkBroken")
	}
}

// 回归：上游把多条事件拼接进一条 WS 消息时,事件循环必须逐条转发而不是断流。
func TestPumpConcatenatedMessage(t *testing.T) {
	concat := evDelta + evCompleted

	terminal, frames, _, _ := pumpWith(t, []string{evCreated, concat})

	if terminal != "response.completed" {
		t.Fatalf("拼接消息应被拆分并以 completed 收尾，得到 terminal=%q", terminal)
	}
	if len(frames) != 3 || frames[1] != evDelta || frames[2] != evCompleted {
		t.Fatalf("拼接消息应逐条转发，得到 %v", frames)
	}
}

// 防御:拼接文档中混有无 type 文档时,拆分仍要成立,
// 无 type 文档跳过、不下发,其余文档正常转发。
func TestPumpConcatenatedWithTypelessDoc(t *testing.T) {
	ping := `{"pong":true}`

	terminal, frames, _, _ := pumpWith(t, []string{evCreated, ping + evDelta + evCompleted})

	if terminal != "response.completed" {
		t.Fatalf("含无 type 文档的拼接应被拆分并以 completed 收尾，得到 terminal=%q", terminal)
	}
	if len(frames) != 3 || frames[1] != evDelta || frames[2] != evCompleted {
		t.Fatalf("无 type 文档应跳过、其余逐条转发，得到 %v", frames)
	}
}

// 回归:无 type 的辅助消息跳过且不下发。
func TestPumpSkipsTypelessEvents(t *testing.T) {
	ping := `{"pong":true}`

	terminal, frames, _, _ := pumpWith(t, []string{evCreated, ping, evDelta, evCompleted})

	if terminal != "response.completed" {
		t.Fatalf("期望正常终态，得到 %q", terminal)
	}
	for _, f := range frames {
		if strings.Contains(f, "pong") {
			t.Fatalf("无 type 消息不应下发: %v", frames)
		}
	}
	if len(frames) != 3 {
		t.Fatalf("期望 3 个 SSE 帧（ping 被跳过），得到 %d: %v", len(frames), frames)
	}
}

// 回归:裸 error 事件已转发后应立即终止,而不是等读超时断流。
func TestPumpBareErrorEventTerminates(t *testing.T) {
	bareErr := `{"type":"error","code":"server_error","message":"upstream busy"}`

	lease := &fakeLease{msgs: [][]byte{[]byte(evCreated), []byte(bareErr)}}
	stream := &fakeForwardStream{}
	var pending [][]byte
	doc, typ, respID, err := readFirstEvent(lease, context.Background(), &pending)
	if err != nil {
		t.Fatalf("readFirstEvent: %v", err)
	}
	var total int64
	terminal, _, pumpErr := pumpWSEvents(stream, lease, pluginconfig.Default(), doc, typ, respID, &pending, &total)

	if terminal != "" || pumpErr == nil {
		t.Fatalf("error 事件应走错误路径，得到 terminal=%q err=%v", terminal, pumpErr)
	}
	frames := sseDataFrames(t, stream)
	if len(frames) != 2 || frames[1] != bareErr {
		t.Fatalf("error 事件应原样转发给宿主中继，得到 %v", frames)
	}
}

// 回归:终态事件后仍有尾随文档时,连接不应回池复用。
func TestPumpTerminalWithTailNotReusable(t *testing.T) {
	tail := `{"type":"response.output_text.delta","delta":"late"}`

	lease := &fakeLease{}
	for _, m := range []string{evCreated, evCompleted + tail} {
		lease.msgs = append(lease.msgs, []byte(m))
	}
	stream := &fakeForwardStream{}
	var pending [][]byte
	doc, typ, respID, err := readFirstEvent(lease, context.Background(), &pending)
	if err != nil {
		t.Fatalf("readFirstEvent: %v", err)
	}
	var total int64
	terminal, _, pumpErr := pumpWSEvents(stream, lease, pluginconfig.Default(), doc, typ, respID, &pending, &total)
	if pumpErr != nil || terminal != "response.completed" {
		t.Fatalf("期望正常终态，得到 terminal=%q err=%v", terminal, pumpErr)
	}
	// forwardWebSocket 的规则:completed 可复用但前提是无尾随文档。
	if terminalReusable(terminal) && len(pending) == 0 {
		t.Fatal("终态后仍有尾随文档，连接不应判定为可复用")
	}
}

func TestReadFirstEventSkipsTypeless(t *testing.T) {
	lease := &fakeLease{msgs: [][]byte{
		[]byte(`{"warmup":true}`),
		[]byte(evCreated),
	}}
	var pending [][]byte
	doc, typ, respID, err := readFirstEvent(lease, context.Background(), &pending)
	if err != nil || typ != "response.created" || respID != "resp_1" {
		t.Fatalf("期望跳过无 type 消息取首个事件，得到 typ=%q respID=%q err=%v", typ, respID, err)
	}
	if string(doc) != evCreated {
		t.Fatal("首事件文档应为 response.created")
	}
}

// 回归（线上 PLUGIN_WS_STREAM「上游 WebSocket 事件不是有效 JSON」）：
// 真实事件的 response 是对象，response ID 取自 response.id。
// 下面事件的前 100 字节与线上报错里的原始字节预览逐字节一致。
func TestParseEventResponseObject(t *testing.T) {
	created := `{"type":"response.created","sequence_number":0,"response":{"id":"resp_03e264e437143c7b016af319d02178","object":"response","status":"in_progress","output":[],"usage":null}}`
	typ, respID, err := parseEvent([]byte(created))
	if err != nil {
		t.Fatalf("合法事件不应报错: %v", err)
	}
	if typ != "response.created" || respID != "resp_03e264e437143c7b016af319d02178" {
		t.Fatalf("期望 response.created / response.id，得到 %q / %q", typ, respID)
	}
}

// response / response.id 形态异常时只丢粘性 ID，不中断事件流。
func TestParseEventToleratesUnexpectedResponseShape(t *testing.T) {
	for _, data := range []string{
		`{"type":"response.created","response":"resp_1"}`,
		`{"type":"response.created","response":null}`,
		`{"type":"response.created","response":[1,2]}`,
		`{"type":"response.created","response":{"id":42}}`,
	} {
		typ, respID, err := parseEvent([]byte(data))
		if err != nil || typ != "response.created" {
			t.Errorf("%s: 期望容忍并取到 type，得到 typ=%q err=%v", data, typ, err)
		}
		if respID != "" {
			t.Errorf("%s: 形态异常时不应取到 response ID，得到 %q", data, respID)
		}
	}
	if _, _, err := parseEvent([]byte(`{"type":7}`)); err == nil {
		t.Error("type 本身不是字符串仍应报错")
	}
}

func TestParseEventAllowsMissingType(t *testing.T) {
	typ, respID, err := parseEvent([]byte(`{"pong":true}`))
	if err != nil {
		t.Fatalf("缺 type 不应报错: %v", err)
	}
	if typ != "" || respID != "" {
		t.Errorf("期望空 type/respID，得到 %q/%q", typ, respID)
	}
	if _, _, err := parseEvent([]byte(`{broken`)); err == nil {
		t.Error("非法 JSON 仍应报错")
	} else if !strings.Contains(err.Error(), `{broken`) {
		t.Errorf("错误文案应包含原始字节预览，得到 %q", err.Error())
	}
	// BOM 与空白容错
	typ, _, err = parseEvent([]byte("\xef\xbb\xbf  {\"type\":\"response.created\"}  "))
	if err != nil || typ != "response.created" {
		t.Errorf("BOM+空白应被容忍，得到 typ=%q err=%v", typ, err)
	}
}

// 回归:SSE 帧超过 gRPC 默认 4 MiB 上限时必须分块发送。
func TestSendSSEEventChunksLargeFrames(t *testing.T) {
	stream := &fakeForwardStream{}
	data := make([]byte, 5<<20) // 5 MiB 负载,单帧约 5 MiB > 4 MiB
	for i := range data {
		data[i] = 'a'
	}
	var total int64
	if err := sendSSEEvent(stream, data, &total); err != nil {
		t.Fatalf("sendSSEEvent: %v", err)
	}
	sends := 0
	var assembled bytes.Buffer
	for _, r := range stream.sent {
		if c := r.GetBodyChunk(); len(c) > 0 {
			sends++
			if len(c) > grpcSendChunkBytes {
				t.Fatalf("单次发送 %d 字节超过分块上限 %d", len(c), grpcSendChunkBytes)
			}
			assembled.Write(c)
		}
	}
	if sends < 5 {
		t.Fatalf("5 MiB 帧应分多次发送，得到 %d 次", sends)
	}
	if total != int64(6+len(data)+2) {
		t.Errorf("total 应计完整帧长，得到 %d", total)
	}
	if !strings.HasSuffix(assembled.String(), "\n\n") {
		t.Error("分块拼接后帧尾必须是 \\n\\n")
	}
}
