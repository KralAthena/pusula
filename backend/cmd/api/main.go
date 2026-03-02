package main

import (
	"context"
	"encoding/json"
	"flag"
	"log"
	"net/http"
	"os"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/pusula/backend/internal/model"
	"github.com/pusula/backend/internal/repo"
	"github.com/pusula/backend/internal/service"
	"github.com/pusula/backend/internal/worker"
	localdb "github.com/pusula/backend/pkg/db"
	"github.com/pusula/backend/pkg/queue"
)

type loginReq struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type registerReq struct {
	Name     string `json:"name"`
	Email    string `json:"email"`
	Password string `json:"password"`
}

type createTenantReq struct {
	Name string `json:"name"`
}

type trackingEventReq struct {
	Type    string         `json:"type"`
	Payload map[string]any `json:"payload"`
}

func main() {
	mode := flag.String("mode", "api", "Run mode: api or worker")
	flag.Parse()

	dbUrl := os.Getenv("DATABASE_URL")
	if dbUrl == "" {
		dbUrl = "postgres://app:app@localhost:5432/app?sslmode=disable"
	}

	redisAddr := os.Getenv("REDIS_ADDR")
	if redisAddr == "" {
		redisAddr = "localhost:6379"
	}

	secret := os.Getenv("JWT_SECRET")
	if secret == "" {
		secret = "verysecretstring"
	}

	pool, err := localdb.NewPool(context.Background(), dbUrl)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer pool.Close()

	if *mode == "api" {
		err = localdb.RunMigrations(dbUrl, "migrations")
		if err != nil {
			log.Printf("Migrations status: %v", err)
		}
	}

	userRepo := repo.NewUserRepo(pool)
	tenantRepo := repo.NewTenantRepo(pool)
	trackingRepo := repo.NewTrackingRepo(pool)

	if *mode == "worker" {
		processor := worker.NewProcessor(redisAddr, trackingRepo)
		if err := processor.Start(); err != nil {
			log.Fatalf("Worker failed: %v", err)
		}
		return
	}

	authSvc := service.NewAuthService(userRepo, secret)
	qClient := queue.NewClient(redisAddr)
	defer qClient.Close()

	r := chi.NewRouter()

	r.Get("/healthz", func(w http.ResponseWriter, req *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("OK"))
	})

	r.Route("/v1", func(r chi.Router) {
		r.Post("/auth/register", func(w http.ResponseWriter, req *http.Request) {
			var in registerReq
			if err := json.NewDecoder(req.Body).Decode(&in); err != nil {
				http.Error(w, err.Error(), http.StatusBadRequest)
				return
			}
			_, err := authSvc.Register(req.Context(), in.Name, in.Email, in.Password)
			if err != nil {
				http.Error(w, err.Error(), http.StatusInternalServerError)
				return
			}
			w.WriteHeader(http.StatusCreated)
			w.Write([]byte(`{"status":"registered"}`))
		})

		r.Post("/auth/login", func(w http.ResponseWriter, req *http.Request) {
			var in loginReq
			if err := json.NewDecoder(req.Body).Decode(&in); err != nil {
				http.Error(w, err.Error(), http.StatusBadRequest)
				return
			}
			access, refresh, err := authSvc.Login(req.Context(), in.Email, in.Password)
			if err != nil {
				http.Error(w, err.Error(), http.StatusUnauthorized)
				return
			}
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusOK)
			json.NewEncoder(w).Encode(map[string]string{
				"accessToken":  access,
				"refreshToken": refresh,
			})
		})

		r.Post("/tenants", func(w http.ResponseWriter, req *http.Request) {
			var in createTenantReq
			if err := json.NewDecoder(req.Body).Decode(&in); err != nil {
				http.Error(w, err.Error(), http.StatusBadRequest)
				return
			}
			t := &model.Tenant{Name: in.Name, Plan: "free"}
			if err := tenantRepo.Create(req.Context(), t); err != nil {
				http.Error(w, err.Error(), http.StatusInternalServerError)
				return
			}
			w.WriteHeader(http.StatusCreated)
			json.NewEncoder(w).Encode(t)
		})

		r.Post("/tenants/{tenantId}/events", func(w http.ResponseWriter, req *http.Request) {
			tenantID := chi.URLParam(req, "tenantId")
			// In real world, we extract UserID from JWT middleware
			userID := "00000000-0000-0000-0000-000000000000" // mocked user id

			var in trackingEventReq
			if err := json.NewDecoder(req.Body).Decode(&in); err != nil {
				http.Error(w, err.Error(), http.StatusBadRequest)
				return
			}

			event := &model.TrackingEvent{
				TenantID: tenantID,
				UserID:   userID,
				Type:     in.Type,
				Payload:  in.Payload,
				At:       time.Now(),
			}

			// Enqueue task for background worker processing instead of synchronous DB insert
			task, err := worker.NewTrackingTask(event)
			if err != nil {
				http.Error(w, "Failed to create task", http.StatusInternalServerError)
				return
			}

			if _, err := qClient.Enqueue(task); err != nil {
				http.Error(w, "Queue failed", http.StatusInternalServerError)
				return
			}

			w.WriteHeader(http.StatusCreated)
			w.Write([]byte(`{"status":"event_queued"}`))
		})
	})

	log.Println("Pusula Core API listening on port 8080")
	if err := http.ListenAndServe(":8080", r); err != nil {
		log.Fatalf("Server failed: %v", err)
	}
}
