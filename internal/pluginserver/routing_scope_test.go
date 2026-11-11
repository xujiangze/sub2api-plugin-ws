package pluginserver

import "testing"

func TestForwardWebSocketContinuationWithHostRoutingHint(t *testing.T) {
	for _, omitted := range []string{"tier", "model_and_tier"} {
		t.Run(omitted, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			headers := map[string]string{
				"session_id": "parent", "X-Codex-Routing-Hint": "model=gpt-6.1-sol;tier=priority",
			}
			id := forwardScopedRequest(t, s, u, headers, map[string]any{"service_tier": "priority", "prompt_cache_key": "child-A"})
			forwardScopedRequest(t, s, u, map[string]string{"session_id": "parent", "X-Codex-Routing-Hint": "model=gpt-6.1-sol"}, map[string]any{"prompt_cache_key": "child-B"})
			fields := map[string]any{"previous_response_id": id}
			if omitted == "tier" {
				headers["X-Codex-Routing-Hint"] = "model=gpt-6.1-sol"
			} else {
				delete(headers, "X-Codex-Routing-Hint")
				fields["model"] = nil
			}
			forwardScopedRequest(t, s, u, headers, fields)
			calls := u.snapshot()
			if calls[0].conn != calls[2].conn {
				t.Fatalf("host-derived hint lost continuation: first=%d continuation=%d", calls[0].conn, calls[2].conn)
			}
		})
	}
}

func TestForwardWebSocketRoutingHintConflictsRemainIsolated(t *testing.T) {
	for _, hint := range []string{"model=other-model", "model=gpt-6.1-sol;tier=flex", "model=gpt-6.1-sol;opaque=changed"} {
		t.Run(hint, func(t *testing.T) {
			u := newScopedWSUpstream(t, 0)
			s := New()
			headers := map[string]string{"X-Codex-Routing-Hint": "model=gpt-6.1-sol;tier=priority"}
			id := forwardScopedRequest(t, s, u, headers, map[string]any{"service_tier": "priority"})
			headers["X-Codex-Routing-Hint"] = hint
			forwardScopedRequest(t, s, u, headers, map[string]any{"previous_response_id": id})
			calls := u.snapshot()
			if calls[0].conn == calls[1].conn {
				t.Fatal("changed routing hint bypassed connection isolation")
			}
		})
	}
}

func TestForwardWebSocketRoutingHintOmissionWithoutPreviousIsIsolated(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	forwardScopedRequest(t, s, u, map[string]string{"X-Codex-Routing-Hint": "model=gpt-6.1-sol;tier=priority"}, map[string]any{"service_tier": "priority"})
	forwardScopedRequest(t, s, u, map[string]string{"X-Codex-Routing-Hint": "model=gpt-6.1-sol"}, nil)
	calls := u.snapshot()
	if calls[0].conn == calls[1].conn {
		t.Fatal("routing omission relaxed arbitrary MRU reuse")
	}
}

func TestForwardWebSocketThreadIDHeaderIsolation(t *testing.T) {
	u := newScopedWSUpstream(t, 0)
	s := New()
	for _, thread := range []string{"child-A", "child-B", "child-A"} {
		forwardScopedRequest(t, s, u, map[string]string{"Thread-Id": thread, "session_id": "parent"}, nil)
	}
	calls := u.snapshot()
	if calls[0].conn == calls[1].conn || calls[0].conn != calls[2].conn {
		t.Fatal("independent Thread-Id must isolate while repeated child must reuse")
	}
}
