package wsbridge

import (
	"crypto/sha256"
	"strconv"
	"strings"
)

type routingScope struct {
	digest [sha256.Size]byte
	model  [sha256.Size]byte
	tier   [sha256.Size]byte
	valid  bool
}

func (s RequestScope) withRoutingHint(values []string) RequestScope {
	if len(values) == 0 {
		s.routing = routingScope{}
		return s
	}
	h := sha256.New()
	for _, value := range values {
		value = strings.TrimSpace(value)
		h.Write([]byte(strconv.Itoa(len(value)) + ":" + value + "\n"))
	}
	var route routingScope
	copy(route.digest[:], h.Sum(nil))
	if len(values) == 1 {
		parts := strings.Split(strings.TrimSpace(values[0]), ";")
		model, ok := strings.CutPrefix(parts[0], "model=")
		if ok && model != "" && model == strings.TrimSpace(model) && !strings.Contains(model, "=") && len(parts) <= 2 {
			route.model = sha256.Sum256([]byte(model))
			route.valid = true
			if len(parts) == 2 {
				tier, hasPrefix := strings.CutPrefix(parts[1], "tier=")
				if !hasPrefix {
					route.valid = false
				}
				switch tier {
				case "priority", "flex", "ultrafast":
					route.tier = sha256.Sum256([]byte(tier))
				default:
					route.valid = false
				}
			}
		}
	}
	s.routing = route
	return s
}

func (s RequestScope) routingCompatibleWith(previous RequestScope) bool {
	if s.routing.digest == previous.routing.digest {
		return true
	}
	old := previous.routing
	if !old.valid || old.model != previous.fields[0] {
		return false
	}
	if old.tier != ([sha256.Size]byte{}) && old.tier != previous.fields[1] {
		return false
	}
	// The host derives this hint from model/tier. Only a proven omission may
	// inherit the old handshake; unknown formats and explicit changes stay strict.
	if s.fields[1] != ([sha256.Size]byte{}) {
		return false
	}
	if s.routing.digest == ([sha256.Size]byte{}) {
		return s.fields[0] == ([sha256.Size]byte{})
	}
	return s.routing.valid && s.routing.model == old.model &&
		s.routing.model == s.fields[0] && s.routing.tier == ([sha256.Size]byte{})
}
