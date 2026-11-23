package pluginserver

import (
	"fmt"
	"testing"
)

func TestPlusResponseChainRetainsPoolAfterCompaction(t *testing.T) {
	for _, ws := range []bool{false, true} {
		t.Run(fmt.Sprintf("websocket=%t", ws), func(t *testing.T) {
			compacted := `{"id":"resp_compacted","object":"response","model":"gpt-5","status":"completed","output":[{"type":"compaction","encrypted_content":"opaque-state"}]}`
			completed := `{"id":"resp_after_compaction","object":"response","model":"gpt-5","status":"completed","output":[]}`
			a := newCacheTransportUpstream(t,
				cacheTransportReply{body: compacted, events: []string{`{"type":"response.completed","response":` + compacted + `}`}},
				cacheTransportReply{body: completed, events: []string{`{"type":"response.completed","response":` + completed + `}`}},
			)
			b := newCacheTransportUpstream(t)
			fallback := newCacheTransportUpstream(t)
			s := New()
			configurePlusWire(t, s, []string{a.srv.URL, b.srv.URL}, fallback.srv.URL, ws)
			requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "", ws))
			requirePlusWireSuccess(t, s, plusWireRequest("", "plus", "resp_compacted", ws))
			a.snapshot(t, 2)
			b.snapshot(t, 0)
			fallback.snapshot(t, 0)
		})
	}
}
