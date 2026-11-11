package wsbridge

import "testing"

func TestContinuationRoutingOmissionRequiresMatchingOriginalBody(t *testing.T) {
	current := NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol"}).withRoutingHint([]string{"model=gpt-6.1-sol"})
	for _, previous := range []RequestScope{
		NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol", ServiceTier: "priority"}).withRoutingHint([]string{"model=gpt-6.1-sol;tier=priority"}),
		NewRequestScope(RequestIdentity{Model: "other", ServiceTier: "priority"}).withRoutingHint([]string{"model=gpt-6.1-sol;tier=priority"}),
		NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol", ServiceTier: "flex"}).withRoutingHint([]string{"model=gpt-6.1-sol;tier=priority"}),
		NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol", ServiceTier: "priority"}).withRoutingHint([]string{"model=gpt-6.1-sol;tier=priority", "other"}),
		NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol", ServiceTier: "priority"}).withRoutingHint([]string{"model=gpt-6.1-sol;opaque=value"}),
	} {
		want := previous == NewRequestScope(RequestIdentity{Model: "gpt-6.1-sol", ServiceTier: "priority"}).withRoutingHint([]string{"model=gpt-6.1-sol;tier=priority"})
		if got := current.compatibleWith(previous); got != want {
			t.Errorf("routing omission compatibility=%v, want %v", got, want)
		}
	}
}

func TestRoutingScopeParsingStaysStrict(t *testing.T) {
	for _, hint := range []string{
		"", "model=", "model= m", "model=m=other", "model=m;priority",
		"model=m;tier=priority;extra=x", "model=m;tier=unknown", "model=m;opaque=x",
	} {
		scope := (RequestScope{}).withRoutingHint([]string{hint})
		if scope.routing.valid {
			t.Errorf("unexpected known routing format: %q", hint)
		}
	}
}
