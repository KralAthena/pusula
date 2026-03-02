package repo

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/pusula/backend/internal/model"
)

type TrackingRepo struct {
	pool *pgxpool.Pool
}

func NewTrackingRepo(pool *pgxpool.Pool) *TrackingRepo {
	return &TrackingRepo{pool: pool}
}

func (r *TrackingRepo) InsertEvent(ctx context.Context, e *model.TrackingEvent) error {
	query := `INSERT INTO TRACKING_EVENT (tenant_id, user_id, type, payload) VALUES ($1, $2, $3, $4) RETURNING id, at`
	return r.pool.QueryRow(ctx, query, e.TenantID, e.UserID, e.Type, e.Payload).Scan(&e.ID, &e.At)
}
