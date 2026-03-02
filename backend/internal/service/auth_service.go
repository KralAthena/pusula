package service

import (
	"context"
	"errors"
	"time"

	"github.com/pusula/backend/internal/model"
	"github.com/pusula/backend/internal/repo"
	"github.com/pusula/backend/pkg/auth"
)

type AuthService struct {
	repo   *repo.UserRepo
	secret []byte
}

func NewAuthService(r *repo.UserRepo, secret string) *AuthService {
	return &AuthService{
		repo:   r,
		secret: []byte(secret),
	}
}

func (s *AuthService) Register(ctx context.Context, name, email, password string) (*model.User, error) {
	hash, err := auth.HashPassword(password)
	if err != nil {
		return nil, err
	}

	u := &model.User{
		Name:         name,
		Email:        email,
		PasswordHash: hash,
	}

	err = s.repo.Create(ctx, u)
	if err != nil {
		return nil, err
	}

	return u, nil
}

func (s *AuthService) Login(ctx context.Context, email, password string) (string, string, error) {
	u, err := s.repo.GetByEmail(ctx, email)
	if err != nil {
		return "", "", errors.New("invalid credentials")
	}

	if err := auth.CheckPassword(u.PasswordHash, password); err != nil {
		return "", "", errors.New("invalid credentials")
	}

	// Sign Access token (e.g. 15 minutes)
	access, err := auth.SignAccess(s.secret, u.ID, "", []string{"member"}, 15*time.Minute)
	if err != nil {
		return "", "", err
	}

	// Sign Refresh token (e.g. 7 days - simpler approach for now)
	refresh, err := auth.SignAccess(s.secret, u.ID, "", []string{"member"}, 7*24*time.Minute)
	if err != nil {
		return "", "", err
	}

	return access, refresh, nil
}
