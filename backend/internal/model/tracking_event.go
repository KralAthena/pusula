package model

import "time"

type TrackingEvent struct {
	ID       string         `json:"id"`
	TenantID string         `json:"tenant_id"`
	UserID   string         `json:"user_id"`
	Type     string         `json:"type"`
	Payload  map[string]any `json:"payload"`
	At       time.Time      `json:"at"`
}
