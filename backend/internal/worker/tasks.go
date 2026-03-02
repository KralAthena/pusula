package worker

import (
	"encoding/json"

	"github.com/hibiken/asynq"
	"github.com/pusula/backend/internal/model"
)

const (
	TypeEventTracking = "event:tracking"
)

func NewTrackingTask(e *model.TrackingEvent) (*asynq.Task, error) {
	payload, err := json.Marshal(e)
	if err != nil {
		return nil, err
	}
	return asynq.NewTask(TypeEventTracking, payload), nil
}
