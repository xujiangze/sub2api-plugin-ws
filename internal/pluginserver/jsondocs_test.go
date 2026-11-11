package pluginserver

import "testing"

func TestSplitConcatenatedJSONDocuments(t *testing.T) {
	created := `{"type":"response.created","sequence_number":0,"response":{"id":"resp_1","object":"response","status":"in_progress"}}`
	delta := `{"type":"response.output_text.delta","sequence_number":1,"item_id":"msg_1","delta":"hi"}`

	cases := []struct {
		name      string
		payload   string
		wantDocs  int
		wantFixed bool
	}{
		{"单条合法事件不拆分", created, 0, false},
		{"两条拼接事件拆分", created + delta, 2, true},
		{"三条拼接事件拆分", created + delta + created, 3, true},
		{"拼接带空白拆分", created + "\n" + delta, 2, true},
		{"真非法 JSON 不修复", created + "{broken", 0, false},
		{"前半损坏不修复", "{broken}" + created, 0, false},
		{"空输入不修复", "", 0, false},
		// v0.3.3 防御性放宽：无 type 文档参与拼接也要拆开，
		// 无 type 文档由事件循环跳过。
		{"拼接含无 type 文档也拆分", created + `{"pong":1}`, 2, true},
		{"BOM 前缀整体单文档不拆", "\xef\xbb\xbf" + created, 0, false},
		{"标量文档参与拼接也拆分", created + `42`, 2, true},
	}
	for _, c := range cases {
		docs, fixed := splitConcatenatedJSONDocuments([]byte(c.payload))
		if fixed != c.wantFixed {
			t.Errorf("%s: 期望 fixed=%v，得到 %v", c.name, c.wantFixed, fixed)
			continue
		}
		if fixed && len(docs) != c.wantDocs {
			t.Errorf("%s: 期望 %d 个文档，得到 %d", c.name, c.wantDocs, len(docs))
		}
	}
}

func TestSplitConcatenatedJSONDocumentsMaxCount(t *testing.T) {
	doc := `{"type":"response.output_text.delta"}`
	payload := make([]byte, 0, len(doc)*17)
	for i := 0; i < 17; i++ {
		payload = append(payload, doc...)
	}
	if _, fixed := splitConcatenatedJSONDocuments(payload); fixed {
		t.Error("超过 16 个文档的负载不应被修复")
	}
	payload = payload[:len(doc)*16]
	docs, fixed := splitConcatenatedJSONDocuments(payload)
	if !fixed || len(docs) != 16 {
		t.Errorf("恰好 16 个文档应拆分：fixed=%v docs=%d", fixed, len(docs))
	}
}
