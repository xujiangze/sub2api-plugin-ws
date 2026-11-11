// jsondocs 移植自 sub2api-bps 参考实现（backend/internal/service/
// openai_sse_json_documents.go）。上游会把多条完整的 Responses 事件拼接进
// 一条 WebSocket 传输消息；严格 json.Unmarshal 会把它当非法 JSON 断流。
//
// v0.3.3 偏离 bps（防御性放宽）：不再要求拼接中的每个文档都带 type，
// bps 同版拆分器会拒绝该形态。无 type 的文档由事件循环按既有语义跳过。
package pluginserver

import (
	"bytes"
	"encoding/json"
	"io"
)

const (
	maxConcatenatedJSONDocuments = 16
	maxConcatenatedJSONBytes     = 16 * 1024 * 1024
)

// utf8BOM：个别上游链路会在消息前混入 BOM，严格 JSON 解析会拒绝。
var utf8BOM = []byte("\xef\xbb\xbf")

// trimJSONPrefix 去除首尾空白与 BOM。
func trimJSONPrefix(payload []byte) []byte {
	return bytes.TrimPrefix(bytes.TrimSpace(payload), utf8BOM)
}

// splitConcatenatedJSONDocuments 把「多条完整 JSON 文档挤在一条传输消息」
// 拆开；文档内容不要求带 type。无法整体拆解（存在非法片段、超出上限）时
// 返回 false，交回正常错误路径。
func splitConcatenatedJSONDocuments(payload []byte) ([][]byte, bool) {
	payload = trimJSONPrefix(payload)
	if len(payload) == 0 || len(payload) > maxConcatenatedJSONBytes || json.Valid(payload) {
		return nil, false
	}

	decoder := json.NewDecoder(bytes.NewReader(payload))
	documents := make([][]byte, 0, 2)
	for {
		var raw json.RawMessage
		err := decoder.Decode(&raw)
		if err != nil {
			if err == io.EOF && len(documents) > 1 {
				return documents, true
			}
			return nil, false
		}
		raw = trimJSONPrefix(raw)
		if len(raw) == 0 {
			continue
		}
		if len(documents) == maxConcatenatedJSONDocuments {
			return nil, false
		}
		documents = append(documents, raw)
	}
}
