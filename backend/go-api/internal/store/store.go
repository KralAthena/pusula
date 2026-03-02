package store

import (
	"context"
	"database/sql"
	"time"

	_ "github.com/lib/pq"
)

// StoredEvent represents an event row in the database.
type StoredEvent struct {
	ID        string    `json:"id"`
	TenantID  string    `json:"tenantId"`
	UserID    string    `json:"userId"`
	Type      string    `json:"type"`
	Amount    float64   `json:"amount"`
	Category  string    `json:"category"`
	CreatedAt time.Time `json:"createdAt"`
}

// Store handles persistence.
type Store struct {
	db *sql.DB
}

// New creates a Store with the given DSN.
func New(ctx context.Context, dsn string) (*Store, error) {
	db, err := sql.Open("postgres", dsn)
	if err != nil {
		return nil, err
	}
	if err := db.PingContext(ctx); err != nil {
		return nil, err
	}
	return &Store{db: db}, nil
}

// Close closes the database connection.
func (s *Store) Close() error {
	return s.db.Close()
}

// RunMigrations runs the init migration (creates tables if not exist).
func (s *Store) RunMigrations(ctx context.Context, sql string) error {
	_, err := s.db.ExecContext(ctx, sql)
	return err
}

// EnsureTenant creates a tenant by id if it does not exist.
func (s *Store) EnsureTenant(ctx context.Context, tenantID string) error {
	_, err := s.db.ExecContext(ctx,
		`INSERT INTO tenants (id, created_at) VALUES ($1, NOW()) ON CONFLICT (id) DO NOTHING`,
		tenantID,
	)
	return err
}

// SaveRefreshToken stores a hashed refresh token.
func (s *Store) SaveRefreshToken(ctx context.Context, tenantID, userID, tokenHash string, expiresAt time.Time) error {
	_, err := s.db.ExecContext(ctx,
		`INSERT INTO refresh_tokens (tenant_id, user_id, token_hash, expires_at) VALUES ($1, $2, $3, $4)`,
		tenantID, userID, tokenHash, expiresAt,
	)
	return err
}

// FindRefreshToken returns the token's tenant_id and user_id if the token exists and is not expired.
func (s *Store) FindRefreshToken(ctx context.Context, tokenHash string) (tenantID, userID string, err error) {
	err = s.db.QueryRowContext(ctx,
		`SELECT tenant_id, user_id FROM refresh_tokens WHERE token_hash = $1 AND expires_at > NOW()`,
		tokenHash,
	).Scan(&tenantID, &userID)
	if err == sql.ErrNoRows {
		return "", "", nil
	}
	return tenantID, userID, err
}

// DeleteRefreshToken removes a refresh token by hash (for rotation).
func (s *Store) DeleteRefreshToken(ctx context.Context, tokenHash string) error {
	_, err := s.db.ExecContext(ctx, `DELETE FROM refresh_tokens WHERE token_hash = $1`, tokenHash)
	return err
}

// InsertEvent adds an event and returns the created event.
func (s *Store) InsertEvent(ctx context.Context, id, tenantID, userID, eventType string, amount float64, category string) error {
	_, err := s.db.ExecContext(ctx,
		`INSERT INTO events (id, tenant_id, user_id, type, amount, category, created_at) VALUES ($1, $2, $3, $4, $5, $6, NOW())`,
		id, tenantID, userID, eventType, amount, category,
	)
	return err
}

// Balance computes balance for a tenant from default starting balance and events.
func (s *Store) Balance(ctx context.Context, tenantID string, defaultBalance float64) (float64, error) {
	var delta sql.NullFloat64
	err := s.db.QueryRowContext(ctx,
		`SELECT COALESCE(SUM(CASE WHEN type = 'INCOME' THEN amount ELSE -amount END), 0) FROM events WHERE tenant_id = $1`,
		tenantID,
	).Scan(&delta)
	if err != nil {
		return 0, err
	}
	return defaultBalance + delta.Float64, nil
}

// ListTransactions returns the last 50 events for a tenant, newest first.
func (s *Store) ListTransactions(ctx context.Context, tenantID string, limit int) ([]StoredEvent, error) {
	if limit <= 0 {
		limit = 50
	}
	rows, err := s.db.QueryContext(ctx,
		`SELECT id, tenant_id, user_id, type, amount, category, created_at FROM events WHERE tenant_id = $1 ORDER BY created_at DESC LIMIT $2`,
		tenantID, limit,
	)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []StoredEvent
	for rows.Next() {
		var e StoredEvent
		if err := rows.Scan(&e.ID, &e.TenantID, &e.UserID, &e.Type, &e.Amount, &e.Category, &e.CreatedAt); err != nil {
			return nil, err
		}
		list = append(list, e)
	}
	return list, rows.Err()
}

