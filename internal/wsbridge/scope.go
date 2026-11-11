package wsbridge

import (
	"crypto/sha256"
	"strings"
)

// RequestIdentity contains stable request fields, not per-turn metadata or input.
type RequestIdentity struct {
	Model          string
	ServiceTier    string
	PromptCacheKey string
	HeaderThread   string
	BodyThread     string
	EmbeddedThread string
}

// RequestScope stores only field digests; its zero value has no request identity.
type RequestScope struct {
	fields  [6][sha256.Size]byte
	routing routingScope
}

func NewRequestScope(identity RequestIdentity) RequestScope {
	var scope RequestScope
	for i, value := range [...]string{
		identity.Model, identity.ServiceTier, identity.PromptCacheKey,
		identity.HeaderThread, identity.BodyThread, identity.EmbeddedThread,
	} {
		if strings.TrimSpace(value) != "" {
			scope.fields[i] = sha256.Sum256([]byte(value))
		}
	}
	return scope
}

// Only an exact previous-response binding may inherit omitted identity fields.
func (s RequestScope) compatibleWith(previous RequestScope) bool {
	for i, field := range s.fields {
		if field != ([sha256.Size]byte{}) && field != previous.fields[i] {
			return false
		}
	}
	return s.routingCompatibleWith(previous)
}
