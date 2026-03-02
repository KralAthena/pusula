# Pusula Backend Servisleri

Flutter uygulamasının ihtiyaç duyduğu servisler: Go API (Postgres), Node Socket (Socket.IO), Python AI. Hepsinin açık olması ideal (AI isteğe bağlı).

## Tek komut (Docker)

Proje kökünden:

```bash
docker compose up -d
```

Postgres (5432), Go (8080), Node (3000), Python (8000) ayağa kalkar. Durdurmak: `docker compose down`.

---

## Ortam değişkenleri

Kök dizindeki `.env.example` dosyasını kopyalayıp `.env` yapın. Önemli değişkenler:

- **Go API:** `DATABASE_URL`, `JWT_SECRET`, `CORS_ORIGINS`, `JWT_ACCESS_EXP`, `JWT_REFRESH_EXP`
- **Node Socket:** `JWT_SECRET` (veya `NODE_JWT_SECRET`), `CORS_ORIGINS`, `PORT`
- **Python AI:** `CORS_ORIGINS`, `RISK_THRESHOLDS`, `PORT`

---

## Manuel çalıştırma

### 0. Postgres

Go API kalıcı veri için Postgres kullanır. Yerelde Postgres çalışıyorsa:

```bash
# Örnek: varsayılan kullanıcı/şifre ile pusula DB
createdb pusula
export DATABASE_URL=postgres://postgres:postgres@localhost:5432/pusula?sslmode=disable
```

### 1. Go API (port 8080)

```bash
cd backend/go-api
go mod tidy
go run .
```

Çıktı: `Pusula Go API http://localhost:8080/v1`

Migration uygulama başlarken otomatik çalışır.

### 2. Node.js Socket (port 3000)

```bash
cd backend/node-socket
npm install
node server.js
```

Çıktı: `Pusula Socket.IO http://localhost:3000`

Bağlantıda JWT gerekir; tenant room’a göre yayın yapılır.

### 3. Python AI (port 8000)

```bash
cd backend/python-ai
pip install -r requirements.txt
python server.py
```

Çıktı: `Pusula AI http://localhost:8000`

Bu servis yoksa uygulama “AI Servisi şu an ulaşılamıyor” yazar.

---

## API özeti (Go)

- `POST /v1/auth/login` — body: `{ "email", "password" }` → accessToken, refreshToken, userId, tenantId
- `POST /v1/auth/refresh` — body: `{ "refreshToken" }` → yeni accessToken, refreshToken
- `GET /v1/tenants/:id/balance` — header: `Authorization: Bearer <access>` → `{ balance }`
- `GET /v1/tenants/:id/transactions` — header: `Authorization: Bearer <access>` → `{ transactions[] }`
- `POST /v1/tenants/:id/events` — body: `{ "type": "EXPENSE"|"INCOME", "payload": { "amount", "category" } }`
- `GET /health` — `{ "status": "ok" }`

JWT’deki `tenantId` ile path’teki `:id` eşleşmezse 403 döner.

OpenAPI: [go-api/docs/openapi.yaml](go-api/docs/openapi.yaml)

---

## Test

```bash
# Go
cd backend/go-api && go test ./...

# Node
cd backend/node-socket && npm run test

# Python
cd backend/python-ai && python -m pytest test_server.py -v
```

---

## İlk test (Windows)

Backend’ler açıkken proje kökünde:

```bash
flutter run -d windows
```

Android emülatörde backend bilgisayarda çalışıyor olmalı; uygulama `10.0.2.2` ile bağlanır. Demo giriş yalnızca `APP_ENV=dev` iken geçerlidir: **admin@pusula.com** / **123123123**.
