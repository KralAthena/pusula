package main

import (
	"os"
	"strconv"
	"strings"
	"time"
)

// Config holds application configuration from environment.
type Config struct {
	Port                 string
	JWTSecret            []byte
	DatabaseURL          string
	CORSOrigins          []string
	JWTAccessExp         time.Duration
	JWTRefreshExp        time.Duration
	DefaultStartingBalance float64
}

func loadConfig() (*Config, error) {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	jwtSecret := os.Getenv("JWT_SECRET")
	if jwtSecret == "" {
		jwtSecret = "pusula-demo-secret-change-in-production"
	}
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		dbURL = "postgres://postgres:postgres@localhost:5432/pusula?sslmode=disable"
	}
	corsOrigins := os.Getenv("CORS_ORIGINS")
	var origins []string
	if corsOrigins != "" {
		origins = strings.Split(strings.TrimSpace(corsOrigins), ",")
		for i := range origins {
			origins[i] = strings.TrimSpace(origins[i])
		}
	} else {
		origins = []string{"*"}
	}
	accessExp := 15 * time.Minute
	if v := os.Getenv("JWT_ACCESS_EXP"); v != "" {
		if d, err := time.ParseDuration(v); err == nil {
			accessExp = d
		}
	}
	refreshExp := 7 * 24 * time.Hour
	if v := os.Getenv("JWT_REFRESH_EXP"); v != "" {
		if d, err := time.ParseDuration(v); err == nil {
			refreshExp = d
		}
	}
	balance := 10000.0
	if v := os.Getenv("DEFAULT_STARTING_BALANCE"); v != "" {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			balance = f
		}
	}
	return &Config{
		Port:                  port,
		JWTSecret:             []byte(jwtSecret),
		DatabaseURL:           dbURL,
		CORSOrigins:           origins,
		JWTAccessExp:          accessExp,
		JWTRefreshExp:         refreshExp,
		DefaultStartingBalance: balance,
	}, nil
}
