package main

import (
	"context"
	"crypto/sha256"
	_ "embed"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"strings"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/gorilla/mux"
	"pusula-api/internal/store"
)

//go:embed migrations/000001_init.up.sql
var migrationSQL string

type LoginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type LoginResponse struct {
	AccessToken  string `json:"accessToken"`
	RefreshToken string `json:"refreshToken"`
	UserID       string `json:"userId"`
	TenantID     string `json:"tenantId"`
}

type RefreshRequest struct {
	RefreshToken string `json:"refreshToken"`
}

type RefreshResponse struct {
	AccessToken  string `json:"accessToken"`
	RefreshToken string `json:"refreshToken"`
}

type EventRequest struct {
	Type    string          `json:"type"`
	Payload json.RawMessage `json:"payload"`
}

type EventPayload struct {
	Amount   float64 `json:"amount"`
	Category string  `json:"category"`
}

type Claims struct {
	Email    string `json:"email"`
	TenantID string `json:"tenantId"`
	jwt.RegisteredClaims
}

var (
	cfg   *Config
	st    *store.Store
)

func hashRefreshToken(token string) string {
	h := sha256.Sum256([]byte(token))
	return hex.EncodeToString(h[:])
}

func hashEmail(s string) uint64 {
	var h uint64
	for i := 0; i < len(s); i++ {
		h = 31*h + uint64(s[i])
	}
	return h
}

func deriveTenantID(email string) string {
	if email == "" {
		return "00000000-0000-0000-0000-000000000000"
	}
	return fmt.Sprintf("00000000-0000-0000-0000-%012x", hashEmail(email)&0xFFFFFFFFFFFF)
}

func createAccessToken(email, tenantID string) (string, error) {
	claims := &Claims{
		Email:    email,
		TenantID: tenantID,
		RegisteredClaims: jwt.RegisteredClaims{
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(cfg.JWTAccessExp)),
			IssuedAt:  jwt.NewNumericDate(time.Now()),
			Subject:   email,
		},
	}
	t := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return t.SignedString(cfg.JWTSecret)
}

func createRefreshToken(email, tenantID string) (string, error) {
	claims := &Claims{
		Email:    email + "-refresh",
		TenantID: tenantID,
		RegisteredClaims: jwt.RegisteredClaims{
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(cfg.JWTRefreshExp)),
			IssuedAt:  jwt.NewNumericDate(time.Now()),
			Subject:   email + "-refresh",
		},
	}
	t := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return t.SignedString(cfg.JWTSecret)
}

func corsMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		origin := r.Header.Get("Origin")
		allowed := false
		for _, o := range cfg.CORSOrigins {
			if o == "*" || o == origin {
				allowed = true
				break
			}
		}
		if allowed {
			if cfg.CORSOrigins[0] == "*" {
				w.Header().Set("Access-Control-Allow-Origin", "*")
			} else {
				w.Header().Set("Access-Control-Allow-Origin", origin)
			}
		}
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
		if r.Method == "OPTIONS" {
			w.WriteHeader(http.StatusOK)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func loginHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}
	var req LoginRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid JSON", http.StatusBadRequest)
		return
	}
	if req.Email == "" || req.Password == "" {
		http.Error(w, "email and password required", http.StatusUnauthorized)
		return
	}

	tenantID := deriveTenantID(req.Email)
	ctx := r.Context()
	if err := st.EnsureTenant(ctx, tenantID); err != nil {
		log.Printf("[LOGIN] EnsureTenant: %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	accessToken, err := createAccessToken(req.Email, tenantID)
	if err != nil {
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}
	refreshToken, err := createRefreshToken(req.Email, tenantID)
	if err != nil {
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}
	refreshHash := hashRefreshToken(refreshToken)
	expiresAt := time.Now().Add(cfg.JWTRefreshExp)
	if err := st.SaveRefreshToken(ctx, tenantID, req.Email, refreshHash, expiresAt); err != nil {
		log.Printf("[LOGIN] SaveRefreshToken: %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(LoginResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		UserID:       req.Email,
		TenantID:     tenantID,
	})
}

func refreshHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}
	var req RefreshRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.RefreshToken == "" {
		http.Error(w, "Invalid JSON or missing refreshToken", http.StatusBadRequest)
		return
	}

	token, err := jwt.ParseWithClaims(req.RefreshToken, &Claims{}, func(t *jwt.Token) (interface{}, error) {
		return cfg.JWTSecret, nil
	})
	if err != nil || !token.Valid {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	claims, ok := token.Claims.(*Claims)
	if !ok {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	email := strings.TrimSuffix(claims.Email, "-refresh")
	if !strings.HasSuffix(claims.Email, "-refresh") {
		email = claims.Email
	}

	refreshHash := hashRefreshToken(req.RefreshToken)
	ctx := r.Context()
	tenantID, userID, err := st.FindRefreshToken(ctx, refreshHash)
	if err != nil || tenantID == "" {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	_ = userID

	if err := st.DeleteRefreshToken(ctx, refreshHash); err != nil {
		log.Printf("[REFRESH] DeleteRefreshToken: %v", err)
	}

	newAccess, _ := createAccessToken(email, tenantID)
	newRefresh, _ := createRefreshToken(email, tenantID)
	newHash := hashRefreshToken(newRefresh)
	expiresAt := time.Now().Add(cfg.JWTRefreshExp)
	if err := st.SaveRefreshToken(ctx, tenantID, email, newHash, expiresAt); err != nil {
		log.Printf("[REFRESH] SaveRefreshToken: %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(RefreshResponse{
		AccessToken:  newAccess,
		RefreshToken: newRefresh,
	})
}

func authMiddleware(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		auth := r.Header.Get("Authorization")
		if auth == "" || !strings.HasPrefix(auth, "Bearer ") {
			http.Error(w, "Unauthorized", http.StatusUnauthorized)
			return
		}
		tokenStr := strings.TrimPrefix(auth, "Bearer ")
		token, err := jwt.ParseWithClaims(tokenStr, &Claims{}, func(t *jwt.Token) (interface{}, error) {
			return cfg.JWTSecret, nil
		})
		if err != nil || !token.Valid {
			http.Error(w, "Unauthorized", http.StatusUnauthorized)
			return
		}
		claims, ok := token.Claims.(*Claims)
		if !ok {
			http.Error(w, "Unauthorized", http.StatusUnauthorized)
			return
		}
		pathTenantID := mux.Vars(r)["tenantId"]
		if pathTenantID != "" && claims.TenantID != pathTenantID {
			http.Error(w, "Forbidden", http.StatusForbidden)
			return
		}
		next.ServeHTTP(w, r)
	}
}

func eventsHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}
	auth := r.Header.Get("Authorization")
	if auth == "" || !strings.HasPrefix(auth, "Bearer ") {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	tokenStr := strings.TrimPrefix(auth, "Bearer ")
	token, err := jwt.ParseWithClaims(tokenStr, &Claims{}, func(t *jwt.Token) (interface{}, error) {
		return cfg.JWTSecret, nil
	})
	if err != nil || !token.Valid {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	claims, ok := token.Claims.(*Claims)
	if !ok {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	vars := mux.Vars(r)
	tenantID := vars["tenantId"]
	if tenantID == "" {
		http.Error(w, "tenantId required", http.StatusBadRequest)
		return
	}
	if claims.TenantID != tenantID {
		http.Error(w, "Forbidden", http.StatusForbidden)
		return
	}

	var req EventRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid JSON", http.StatusBadRequest)
		return
	}
	var payload EventPayload
	_ = json.Unmarshal(req.Payload, &payload)
	if payload.Amount <= 0 || (req.Type != "EXPENSE" && req.Type != "INCOME") {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusCreated)
		json.NewEncoder(w).Encode(map[string]bool{"ok": true})
		return
	}

	eventID := fmt.Sprintf("evt-%d", time.Now().UnixNano())
	ctx := r.Context()
	if err := st.InsertEvent(ctx, eventID, tenantID, claims.Email, req.Type, payload.Amount, payload.Category); err != nil {
		log.Printf("[EVENT] InsertEvent: %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}
	log.Printf("[EVENT] type=%s payload=%s", req.Type, string(req.Payload))

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	json.NewEncoder(w).Encode(map[string]bool{"ok": true})
}

func balanceHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}
	vars := mux.Vars(r)
	tenantID := vars["tenantId"]
	if tenantID == "" {
		http.Error(w, "tenantId required", http.StatusBadRequest)
		return
	}
	ctx := r.Context()
	balance, err := st.Balance(ctx, tenantID, cfg.DefaultStartingBalance)
	if err != nil {
		log.Printf("[BALANCE] %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]float64{"balance": balance})
}

func transactionsHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}
	vars := mux.Vars(r)
	tenantID := vars["tenantId"]
	if tenantID == "" {
		http.Error(w, "tenantId required", http.StatusBadRequest)
		return
	}
	ctx := r.Context()
	list, err := st.ListTransactions(ctx, tenantID, 50)
	if err != nil {
		log.Printf("[TRANSACTIONS] %v", err)
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]interface{}{"transactions": list})
}

func rootHandler(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]string{
		"service": "Pusula API",
		"status":  "ok",
		"docs":    "POST /v1/auth/login, POST /v1/auth/refresh, GET /v1/tenants/:id/balance, GET /v1/tenants/:id/transactions, POST /v1/tenants/:id/events",
	})
}

func healthHandler(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}

func main() {
	var err error
	cfg, err = loadConfig()
	if err != nil {
		log.Fatal(err)
	}

	ctx := context.Background()
	st, err = store.New(ctx, cfg.DatabaseURL)
	if err != nil {
		log.Fatalf("DB: %v", err)
	}
	defer st.Close()

	if err := st.RunMigrations(ctx, migrationSQL); err != nil {
		log.Printf("Migration warning: %v", err)
	}

	r := mux.NewRouter()
	r.HandleFunc("/v1", rootHandler).Methods("GET")
	r.HandleFunc("/v1/", rootHandler).Methods("GET")
	r.HandleFunc("/health", healthHandler).Methods("GET")
	r.HandleFunc("/v1/auth/login", loginHandler).Methods("POST")
	r.HandleFunc("/v1/auth/refresh", refreshHandler).Methods("POST")
	r.HandleFunc("/v1/tenants/{tenantId}/events", eventsHandler).Methods("POST")
	r.HandleFunc("/v1/tenants/{tenantId}/balance", authMiddleware(balanceHandler)).Methods("GET")
	r.HandleFunc("/v1/tenants/{tenantId}/transactions", authMiddleware(transactionsHandler)).Methods("GET")

	addr := ":" + cfg.Port
	log.Printf("Pusula Go API http://localhost%s/v1", addr)
	if err := http.ListenAndServe(addr, corsMiddleware(r)); err != nil {
		log.Fatal(err)
	}
}
