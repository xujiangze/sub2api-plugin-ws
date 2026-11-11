package pluginserver

import (
	"context"
	"errors"
	"testing"
	"testing/synctest"
	"time"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig"
)

type timedLease struct {
	fakeLease
	delays    []time.Duration
	deadlines []time.Time
}

func (l *timedLease) Read(ctx context.Context) ([]byte, error) {
	deadline, _ := ctx.Deadline()
	l.deadlines = append(l.deadlines, deadline)
	if len(l.delays) == 0 {
		<-ctx.Done()
		return nil, ctx.Err()
	}
	delay := l.delays[0]
	l.delays = l.delays[1:]
	timer := time.NewTimer(delay)
	defer timer.Stop()
	select {
	case <-ctx.Done():
		return nil, ctx.Err()
	case <-timer.C:
		return l.fakeLease.Read(ctx)
	}
}

func TestFirstEventTimeoutIncludesTypelessMessages(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		lease := &timedLease{
			fakeLease: fakeLease{msgs: [][]byte{[]byte(`{"warmup":true}`), []byte(evCreated)}},
			delays:    []time.Duration{20 * time.Second, 20 * time.Second},
		}
		started := time.Now()
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()
		var pending [][]byte
		_, _, _, err := readFirstEvent(lease, ctx, &pending)
		if !errors.Is(err, context.DeadlineExceeded) || time.Since(started) != 30*time.Second {
			t.Fatalf("typeless message reset first-event timeout: elapsed=%s err=%v", time.Since(started), err)
		}
		if len(lease.deadlines) != 2 || !lease.deadlines[0].Equal(lease.deadlines[1]) {
			t.Fatal("first-event reads must share one deadline")
		}
	})
}

func TestEventReadTimeoutRenewsDuringLongRequest(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		lease := &timedLease{
			fakeLease: fakeLease{msgs: [][]byte{[]byte(evDelta), []byte(`{"pong":true}`), []byte(evCompleted)}},
			delays:    []time.Duration{600 * time.Second, 600 * time.Second, 600 * time.Second},
		}
		cfg := pluginconfig.Default()
		cfg.IdleWebSocketTimeoutSeconds = 90
		stream := &fakeForwardStream{}
		var pending [][]byte
		var total int64
		started := time.Now()
		terminal, _, err := pumpWSEvents(stream, lease, cfg, []byte(evCreated), "response.created", "resp_1", &pending, &total)
		if err != nil || terminal != "response.completed" || time.Since(started) != 1800*time.Second {
			t.Fatalf("long active request failed: terminal=%q elapsed=%s err=%v", terminal, time.Since(started), err)
		}
		for i, deadline := range lease.deadlines {
			want := started.Add(time.Duration(900+i*600) * time.Second)
			if !deadline.Equal(want) {
				t.Errorf("read %d deadline=%s, want %s", i, deadline, want)
			}
		}
		if got := len(sseDataFrames(t, stream)); got != 3 {
			t.Errorf("typeless message must be skipped, got %d frames", got)
		}
	})
}

func TestEventReadTimeoutStillLimitsSilence(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		lease := &timedLease{
			fakeLease: fakeLease{msgs: [][]byte{[]byte(evCompleted)}},
			delays:    []time.Duration{901 * time.Second},
		}
		var total int64
		var pending [][]byte
		started := time.Now()
		terminal, _, err := pumpWSEvents(&fakeForwardStream{}, lease, pluginconfig.Default(), []byte(evCreated), "response.created", "resp_1", &pending, &total)
		if terminal != "" || !errors.Is(err, context.DeadlineExceeded) || time.Since(started) != 900*time.Second {
			t.Fatalf("silent read timeout: terminal=%q elapsed=%s err=%v", terminal, time.Since(started), err)
		}
	})
}
