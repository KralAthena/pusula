# Pusula

**Açık kaynak, polyglot full-stack harcama takip uygulaması.** Gerçek veri akışı, gerçek zamanlı bildirim (Socket.IO), AI destekli analiz, JWT + refresh token ve Postgres ile kalıcı veri.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Go](https://img.shields.io/badge/Go-00ADD8?logo=go&logoColor=white)
![Node](https://img.shields.io/badge/Node.js-339933?logo=node.js&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)

## Özete genel bakış

- **Amaç:** Kişisel ve kurumsal harcamaları merkezi bir yerden takip etmek, bütçe sağlığını izlemek ve riskli durumları AI ile önceden görmek.
- **Platform:** Flutter ile çoklu platform (Android, iOS, Web, Desktop) istemci.
- **Backend:** Go API + Node Socket.IO + Python AI servisleri, Postgres üzerinde kalıcı veri.

## Teknik özet

| Katman | Teknoloji |
|--------|-----------|
| **Client** | Flutter, Riverpod, GoRouter, Dio (token refresh), Socket.IO Client |
| **API** | Go (Gorilla Mux), JWT + refresh, Postgres, tenant izolasyonu |
| **Realtime** | Node.js, Socket.IO, JWT + tenant room |
| **AI** | Python, Flask, contract + health |

---

## Proje yapısı

```text
.
├─ lib/                    # Flutter client kodu
│  ├─ core/                # Tema, common widget'lar, util'ler
│  └─ features/            # Özellik bazlı modüller (home, transactions, statistics, vb.)
├─ backend/
│  ├─ go-api/              # REST API (JWT, Postgres, migration'lar)
│  ├─ node-socket/         # Socket.IO realtime sunucu
│  └─ python-ai/           # Analiz ve risk hesaplama servisi
├─ docker-compose.yml      # Tüm backend servislerini ayağa kaldıran orkestrasyon
├─ .env.example            # Örnek ortam değişkenleri
└─ README.md               # Bu dosya
```

## Mimari

```mermaid
flowchart LR
  subgraph client [Flutter App]
    UI[UI]
    State[Riverpod]
    UI --> State
  end
  subgraph backend [Backend]
    Go[Go API 8080]
    Node[Node Socket 3000]
    Python[Python AI 8000]
    DB[(Postgres)]
  end
  State -->|REST JWT + refresh| Go
  State -->|WS + token| Node
  State -->|REST| Python
  Go --> DB
```

## Hızlı başlangıç (tek komut)

```bash
cp .env.example .env   # İsteğe bağlı: JWT_SECRET vb. düzenle
docker compose up -d
flutter pub get
flutter run
```

- **Windows masaüstü:** `flutter run -d windows`
- **Android emülatör:** Backend bilgisayarda çalışıyor olmalı; uygulama `10.0.2.2` ile host’a bağlanır.

**Demo giriş (sadece `APP_ENV=dev` iken):** admin@pusula.com / 123123123.

---

## Ortam değişkenleri

Örnekler `.env.example` dosyasında. Docker Compose bu değişkenleri kullanır.

| Değişken | Açıklama |
|----------|----------|
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Postgres bağlantı bilgisi |
| `JWT_SECRET` | Go API ve Node Socket için JWT imza secret (production’da zorunlu) |
| `CORS_ORIGINS` | Virgülle ayrılmış izin verilen origin’ler; dev’de `*` |
| `RISK_THRESHOLDS` | Python AI eşikleri (örn. `2500,5000`) |

Flutter tarafında host/port override için `--dart-define` kullanın (aşağıda).

---

## Kurulum

### 1. Backend (Docker – önerilen)

```bash
docker compose up -d
```

Postgres (5432), Go API (8080), Node Socket (3000), Python AI (8000) ayağa kalkar. Go API ilk açılışta migration’ları çalıştırır.

### 2. Backend (manuel)

[backend/README.md](backend/README.md) içinde her servisi ayrı terminalde çalıştırma ve Postgres bağlantısı anlatılıyor.

### 3. Flutter

```bash
flutter pub get
flutter run
```

Flutter tarafında `lib/features` altında modüler bir yapı kullanılır. Yeni bir ekran veya özellik eklerken mevcut feature yapısını takip etmeniz önerilir.

---

## Host ve URL override

Uygulama varsayılan olarak:

- **Android emülatör:** API/Socket/AI → `http://10.0.2.2:PORT`
- **iOS / Windows / macOS:** `http://127.0.0.1:PORT`

Farklı makine veya port için:

```bash
flutter run --dart-define=API_URL=http://HOST:8080/v1 --dart-define=SOCKET_URL=http://HOST:3000 --dart-define=AI_URL=http://HOST:8000
```

**Demo modu (bypass sadece dev’de):**

```bash
flutter run --dart-define=APP_ENV=dev
```

---

## Test

```bash
# Flutter
flutter test
dart format --set-exit-on-changed .

# Go
cd backend/go-api && go test ./...

# Node
cd backend/node-socket && npm ci && npm run test

# Python
cd backend/python-ai && pip install -r requirements.txt && python -m pytest test_server.py -v
```

---

## API örnekleri (curl)

**Login:**

```bash
curl -s -X POST http://localhost:8080/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@pusula.com","password":"123"}' | jq
```

**Refresh token:**

```bash
curl -s -X POST http://localhost:8080/v1/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken":"<refresh_token>"}' | jq
```

**Bakiye (Authorization: Bearer &lt;access_token&gt;):**

```bash
curl -s http://localhost:8080/v1/tenants/<tenantId>/balance \
  -H "Authorization: Bearer <access_token>" | jq
```

**İşlem listesi:**

```bash
curl -s http://localhost:8080/v1/tenants/<tenantId>/transactions \
  -H "Authorization: Bearer <access_token>" | jq
```

**Event (harcama) ekleme:**

```bash
curl -s -X POST http://localhost:8080/v1/tenants/<tenantId>/events \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <access_token>" \
  -d '{"type":"EXPENSE","payload":{"amount":50,"category":"Food"}}' | jq
```

**Health:**

```bash
curl -s http://localhost:8080/health
curl -s http://localhost:3000/health
curl -s http://localhost:8000/health
```

OpenAPI: [backend/go-api/docs/openapi.yaml](backend/go-api/docs/openapi.yaml)

---

## Özellikler

- JWT giriş + **refresh token** (401’de otomatik yenileme; başarısızsa logout).
- **Demo bypass** yalnızca `APP_ENV=dev` iken (production’da kapalı).
- Bakiye ve işlemler **Postgres**’te kalıcı; restart sonrası veri durur.
- Tenant izolasyonu: JWT’deki `tenantId` ile path eşleşmezse 403.
- Socket.IO: Bağlantıda JWT; **tenant room** ile yayın sadece ilgili tenant’a.
- AI analiz: Risk, kategori dağılımı, öneriler; eşikler env’den.

---

## Katkı rehberi (özet)

- **Issue açın:** Hata, öneri veya yeni özellik için önce GitHub üzerinde issue açın.
- **Branch stratejisi:** `feature/...`, `bugfix/...` veya `chore/...` formatında branch isimleri kullanın.
- **Commit mesajları:** Kısa ve anlamlı İngilizce/Türkçe (örn. `feat: add transaction statistics screen`).
- **Kod stili:**
  - Flutter: `flutter format` / `dart format` ve `flutter_lints` uyarılarına dikkat edin.
  - Go: `go fmt ./...`
  - Node: Projede tanımlı ESLint/Prettier komutlarını kullanın (bkz. `backend/node-socket`).
  - Python: `black`, `flake8` veya projede tanımlı linter'lar.
- **Testler:** Mümkün olduğunca ilgili modül için test ekleyin veya mevcut testleri çalıştırdığınızdan emin olun.

Daha detaylı katkı kuralları için [CONTRIBUTING.md](CONTRIBUTING.md) dosyasına bakabilirsiniz.

---

## Lisans

Bu proje için henüz lisans seçilmemiş olabilir. Açık kaynak olarak yayınlamadan önce bir lisans (örneğin MIT, Apache-2.0 vb.) seçip kök dizine `LICENSE` dosyası eklemeniz önerilir.

[Flutter dokümantasyonu](https://docs.flutter.dev/) | [Backend detay](backend/README.md)
