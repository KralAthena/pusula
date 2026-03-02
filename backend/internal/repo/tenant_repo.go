package repo

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/pusula/backend/internal/model"
)

type TenantRepo struct {
	pool *pgxpool.Pool
}

func NewTenantRepo(pool *pgxpool.Pool) *TenantRepo {
	return &TenantRepo{pool: pool}
}

func (r *TenantRepo) Create(ctx context.Context, t *model.Tenant) error {
	query := `INSERT INTO TENANT (name) VALUES ($1) RETURNING id, plan, created_at`
	return r.pool.QueryRow(ctx, query, t.Name).Scan(&t.ID, &t.Plan, &t.CreatedAt)
}
