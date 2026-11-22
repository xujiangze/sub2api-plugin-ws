// Package codexcache keeps known GPT-6.2 defaults in the cacheable input prefix.
package codexcache

import (
	"container/list"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"sync"
	"time"
)

// Identity partitions response chains without retaining credentials or prompts.
type Identity struct {
	AccountID int64
	Upstream  [sha256.Size]byte
	Scope     [sha256.Size]byte
}

type Options struct {
	Capacity int
	TTL      time.Duration
	Now      func() time.Time
}

type chainKey struct {
	identity Identity
	model    string
	response string
}

type chainEntry struct {
	key     chainKey
	expires time.Time
}

type Cache struct {
	mu       sync.Mutex
	entries  map[chainKey]*list.Element
	order    *list.List
	capacity int
	ttl      time.Duration
	now      func() time.Time
	epoch    uint64
}

// Pending may be recorded only after the corresponding response completes.
type Pending struct {
	key   chainKey
	epoch uint64
}

// Model is the exact requested model for validating completion observations.
func (p *Pending) Model() string {
	if p == nil {
		return ""
	}
	return p.key.model
}

func New(options Options) *Cache {
	if options.Capacity <= 0 {
		options.Capacity = 4096
	}
	if options.TTL <= 0 {
		options.TTL = 30 * time.Minute
	}
	if options.Now == nil {
		options.Now = time.Now
	}
	return &Cache{
		entries: make(map[chainKey]*list.Element), order: list.New(),
		capacity: options.Capacity, ttl: options.TTL, now: options.Now,
	}
}

// These are exact decoded templates from host 8678e88, not model-name aliases.
func defaultDigest(model string) string {
	switch model {
	case "gpt-6.2-sol":
		return "fe5b2de478b7122e403f936d5994a8bb08e104281c9604ac5cd3391f4886cea5"
	case "gpt-6.2-astra":
		return "352874c1758867ea0bdc2dabd3362df33342ba24d46bac360b4ad7bc9f1a42f8"
	default:
		return ""
	}
}

func knownDefault(model, instructions string) bool {
	digest := defaultDigest(model)
	if digest == "" {
		return false
	}
	sum := sha256.Sum256([]byte(instructions))
	return hex.EncodeToString(sum[:]) == digest
}

// Prepare fails open for unknown content. It never appends a prefix to a delta.
func (c *Cache) Prepare(body []byte, identity Identity) ([]byte, *Pending) {
	var fields map[string]json.RawMessage
	if c == nil || json.Unmarshal(body, &fields) != nil || fields == nil {
		return body, nil
	}
	var model, instructions string
	if json.Unmarshal(fields["model"], &model) != nil || defaultDigest(model) == "" ||
		json.Unmarshal(fields["instructions"], &instructions) != nil || !knownDefault(model, instructions) {
		return body, nil
	}
	if !unambiguousJSON(body) {
		return body, nil
	}
	for _, field := range []string{"conversation", "context_management"} {
		if _, exists := fields[field]; exists {
			return body, nil
		}
	}
	if raw, exists := fields["truncation"]; exists {
		if mode, ok := jsonString(raw); !ok || mode != "disabled" {
			return body, nil
		}
	}
	var input []json.RawMessage
	if json.Unmarshal(fields["input"], &input) != nil || input == nil {
		return body, nil
	}
	for _, item := range input {
		if !supportedInput(item) {
			return body, nil
		}
	}

	key := chainKey{identity: identity, model: model}
	c.mu.Lock()
	epoch := c.epoch
	if raw, exists := fields["previous_response_id"]; exists {
		var previous string
		if json.Unmarshal(raw, &previous) != nil || !validResponseID(previous) {
			c.mu.Unlock()
			return body, nil
		}
		key.response = previous
		entry := c.entries[key]
		if entry == nil || !c.now().Before(entry.Value.(chainEntry).expires) {
			if entry != nil {
				c.remove(entry)
			}
			c.mu.Unlock()
			return body, nil
		}
		c.order.MoveToFront(entry)
		c.mu.Unlock()
	} else {
		c.mu.Unlock()
		if len(input) == 0 || !hasDefaultPrefix(input[0], instructions) {
			input = append([]json.RawMessage{defaultPrefix(instructions)}, input...)
			fields["input"], _ = json.Marshal(input)
		}
	}
	fields["instructions"] = json.RawMessage(`""`)
	rewritten, err := json.Marshal(fields)
	if err != nil {
		return body, nil
	}
	key.response = ""
	return rewritten, &Pending{key: key, epoch: epoch}
}

func validResponseID(id string) bool {
	if id == "" || len(id) > 512 {
		return false
	}
	for _, r := range id {
		if r <= ' ' || r == 127 {
			return false
		}
	}
	return true
}

// Complete records only a caller-verified successful upstream response.
func (c *Cache) Complete(pending *Pending, responseID string) {
	if c == nil || pending == nil || !validResponseID(responseID) {
		return
	}
	c.mu.Lock()
	defer c.mu.Unlock()
	if pending.epoch != c.epoch {
		return
	}
	now := c.now()
	for element := c.order.Back(); element != nil; {
		previous := element.Prev()
		if !now.Before(element.Value.(chainEntry).expires) {
			c.remove(element)
		}
		element = previous
	}
	key := pending.key
	key.response = responseID
	if existing := c.entries[key]; existing != nil {
		c.remove(existing)
	}
	c.entries[key] = c.order.PushFront(chainEntry{key: key, expires: now.Add(c.ttl)})
	for c.order.Len() > c.capacity {
		c.remove(c.order.Back())
	}
}

// Clear also prevents in-flight requests from repopulating an old generation.
func (c *Cache) Clear() {
	if c == nil {
		return
	}
	c.mu.Lock()
	defer c.mu.Unlock()
	c.epoch++
	clear(c.entries)
	c.order.Init()
}

func (c *Cache) remove(element *list.Element) {
	delete(c.entries, element.Value.(chainEntry).key)
	c.order.Remove(element)
}
