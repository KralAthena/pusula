package worker

import (
	"context"
	"encoding/json"
	"log"

	"github.com/hibiken/asynq"
	"github.com/pusula/backend/internal/model"
	"github.com/pusula/backend/internal/repo"
)

type Processor struct {
	srv          *asynq.Server
	mux          *asynq.ServeMux
	trackingRepo *repo.TrackingRepo
}

func NewProcessor(redisAddr string, tRepo *repo.TrackingRepo) *Processor {
	srv := asynq.NewServer(
		asynq.RedisClientOpt{Addr: redisAddr},
		asynq.Config{
			Concurrency: 10,
		},
	)

	mux := asynq.NewServeMux()
	p := &Processor{
		srv:          srv,
		mux:          mux,
		trackingRepo: tRepo,
	}

	p.mux.HandleFunc(TypeEventTracking, p.handleTrackingEvent)

	return p
}

func (p *Processor) Start() error {
	log.Println("Worker started listening for tasks")
	return p.srv.Start(p.mux)
}

func (p *Processor) Stop() {
	p.srv.Stop()
}

func (p *Processor) handleTrackingEvent(ctx context.Context, t *asynq.Task) error {
	var e model.TrackingEvent
	if err := json.Unmarshal(t.Payload(), &e); err != nil {
		return err
	}

	err := p.trackingRepo.InsertEvent(ctx, &e)
	if err != nil {
		log.Printf("Failed to insert event tracking task: %v", err)
		return err
	}
	log.Printf("Successfully processed event tracking for UserID: %s", e.UserID)
	return nil
}
