# Go ile Üretim Hazır SaaS Backend (Mobil Uygulama Eşleşimli) — Derin Araştırma ve Uygulanabilir Blueprint

## Özet

Bu rapor, Flutter ile geliştirilecek **yeni bir mobil proje**ye (FitTrack değil) eşlik edecek şekilde, **Go tabanlı üretim-hazır bir SaaS backend’i**ni GitHub’da “standout” olacak seviyede açık kaynak olarak yayımlamak için **analitik ve uygulanabilir** bir yol haritası sunar. Amaç; yalnızca “CRUD + JWT” değil, gerçek dünyada beklenen unsurları içeren bir iskelet üretmektir: **multi-tenant (opsiyonel), güvenli auth, Postgres, Redis cache, queue/worker, OpenAPI kontratları, rate limiting, observability (metrics+tracing+logging), Docker/Kubernetes deploy, CI/CD ve test stratejisi**.

Pazar tarafında mHealth/fitness/habit uygulamalarındaki büyüme, “değer sunan uygulamalarda ödeme” eğilimi ve Türkiye’de yüksek mobil/internet penetrasyonu; mobil eşleşimli bir SaaS backend starter projesi için güçlü bir “portfolio signal” üretir. Global mHealth app pazarı için 2024’te **37.5B USD** seviye ve 2030’a doğru **86.37B USD** projeksiyonu raporlanıyor. citeturn14search0 Health & Fitness uygulama indirmeleri 2024’te **3.6 milyar** seviyesine çıkmış durumda. citeturn14search1 Türkiye için internet kullanıcı sayısı ve mobil bağlantı oranları yüksek; bu da mobil uygulama + backend kombinasyonunu “yayınlanabilir ve denetlenebilir” bir açık kaynak projeye dönüştürmek için uygun bir ekosistem sunuyor. citeturn14search2

FitTrack iptal edildiği için bu rapor, veri modeli ve endpoint’leri “fitness/habit” örnekleri içerecek şekilde **modüler örnek domain** olarak ele alır; ancak çekirdek SaaS katmanı (auth, tenant, billing-ready, audit, limits, observability) **her mobil projeye uyarlanabilir**.

**Önerilen çekirdek yığın (default):**
- **Go + net/http + chi router** (minimal, maintainable REST) citeturn17search0  
- **Postgres + pgx** (yüksek performanslı sürücü/toolkit) citeturn16search1  
- **SQL migrations: golang-migrate** (CLI + lib) citeturn16search3turn16search19  
- **Redis + go-redis** (cache + distributed primitives) citeturn17search2turn17search14  
- **Queue: Asynq (Redis-backed)** citeturn17search3turn17search15  
- **OpenAPI-first: oapi-codegen** (server stub + model generation) citeturn17search1  
- **Metrics: Prometheus client** citeturn18search0turn18search15  
- **Tracing: OpenTelemetry-Go** citeturn18search4  
- **Lint/CI: golangci-lint + setup-go** citeturn18search2turn19search2  
- **Load test: k6** citeturn18search1turn18search21  

## Hedef kullanıcı profili ve pazar analizi

Bu backend projesi bir “ürün” değil, ama GitHub’da iyi konumlandırılırsa iki kitleye hitap eder:  
1) **Mobil geliştiriciler / indie makers:** Mobil uygulamaya eşlik eden güvenilir backend iskeleti ister.  
2) **Startuplar / küçük ekipler:** 4–6 hafta içinde MVP çıkarmak ve sonra ölçeklemek ister.

### Global pazar sinyalleri (veri kaynaklı)
- Global mHealth app pazar büyüklüğü 2024’te **37.5B USD** olarak verilmiş ve 2030’a **86.37B USD** projekte ediliyor. citeturn14search0  
- Mobil Health & Fitness uygulama indirmeleri 2024’te **3.6B** ile yeni zirveye ulaşıyor (iOS+Google Play). citeturn14search1  
Bu iki veri, “mobil + backend” ekosisteminin sürdürülebilir büyüklüğünü ve açık kaynak starter kit’lerin “yüksek talep” görebileceğini gösterir.

### Türkiye pazarı (veri kaynaklı)
- Türkiye dijital raporunda internet kullanıcı sayısı ve mobil kullanım metrikleri yüksek; bu da mobil ürün denemelerinin hızlı yayılabildiğine işaret ediyor. citeturn14search2  
- Türkiye Health & Fitness uygulama performansı özelinde Sensor Tower’ın Q4 2024 analizi; indirme, gelir ve aktif kullanıcı trendlerini ortaya koyuyor (kategori dinamiklerini anlamak için yararlı). citeturn14search5  

**Pazar çıkarımı (uygulanabilir):**  
Açık kaynak bir Go SaaS backend projesi; “Türkiye pazarına ürün satma”dan ziyade, global GitHub kitlesine hitap edecek şekilde **dökümantasyon, demo ve ölçüm** ile parlatılırsa daha çok değer üretir. (Yani hedef: “GitHub yıldızı + iş görüşmesinde kanıt”.)

### Rekabet & monetizasyon (proje bağlamı)
Bu proje “open-source starter kit” olduğu için monetizasyon doğrudan satış olmayabilir; ancak:
- **Freemium/Hosted**: OSS core + ücretli managed hosting (ileri aşama).
- **B2B**: Ajans/danışmanlık—repo “referans mimari” olarak.
- **Şablon plus**: ücretli template (private repo) modeli, Go topluluğunda da görülür (SaaS template tartışmaları ve “edge-case” maliyeti vurgulanıyor). citeturn1search15  
- Fitness tarafında subscription ekonomisi güçlü: Strava gibi oyuncuların premium gelirleri ve değerlemeleri, “premium katma değer”in önemini vurgular. citeturn14news40  

## Benzer açık kaynak projeler (GitHub) — seçilmiş, kapsamlı liste + karşılaştırma

Aşağıdaki liste “SaaS backend / multi-tenant / auth / production-ready template / clean architecture” odaklı Go projelerinden **en alakalı olanların** kürasyonudur (en az 12). “Exhaustive” ifadesini operasyonel olarak: **GitHub arama + topic taramasıyla erişilebilen, doğrudan backend iskeleti veya SaaS-ready altyapı sunan** projeler olarak ele aldım.

### Repo linkleri (tamamı kod bloğunda)
```text
1  https://github.com/raseels-repos/golang-saas-starter-kit
2  https://github.com/go-saas/saas
3  https://github.com/devinterface/startersaas-go-api
4  https://github.com/p2p-b2b/go-rest-api-service-template
5  https://github.com/gjovanovicst/golang-auth-api
6  https://github.com/gothinkster/golang-gin-realworld-example-app
7  https://github.com/aliml92/realworld-gin-sqlc
8  https://github.com/ThreeDotsLabs/wild-workouts-go-ddd-example
9  https://github.com/ardanlabs/service
10 https://github.com/evrone/go-clean-template
11 https://github.com/bxcodec/go-clean-arch
12 https://github.com/slavtov/clean-architecture
13 https://github.com/go-kratos/kratos-layout
14 https://github.com/go-kratos/kratos
15 https://github.com/pocketbase/pocketbase
16 https://github.com/denyherianto/go-fiber-clean-boilerplate
17 https://github.com/kjanat/chatlogger-api-go
```

### Karşılaştırma tablosu (özet)

| ID | Proje tipi | Lisans | “Aktiflik” sinyali | Öne çıkan özellikler | Ne tekrar kullanılır? |
|---|---|---|---|---|---|
| 1 | SaaS starter kit | Apache-2.0 citeturn3view0 | 250 commit, release yok citeturn3view0 | SaaS için “fraud/misuse” odaklı başlangıç toolkit’i citeturn3view0 | Repo yapısı, docker-compose, starter patterns, guardrail yaklaşımı |
| 2 | Multi-tenancy framework | MIT citeturn4view0 | Latest release Oct 2023 citeturn4view0 | Single/multi/hybrid tenancy, sharding/resolver, çok framework desteği citeturn0search2turn4view0 | Tenant isolation stratejileri + örnekler |
| 3 | SaaS API + Stripe | MIT citeturn3view2 | Release/Activity var citeturn3view2 | Stripe webhook entegrasyonu, SaaS API iskeleti citeturn3view2 | Billing/webhook akışı (doğrudan kopya yerine “pattern”) |
| 4 | REST API service template | Apache-2.0 (repo) citeturn4view2 | 435 commit + integration tests citeturn4view2 | Multi-tenant auth/authorization, perf optimizasyon, kapsamlı test citeturn4view2 | Test altyapısı, perf notları, tenant + RBAC yaklaşımı |
| 5 | Auth API (prod-ready) | MIT citeturn5view1 | Stars/forks yüksek, Code of conduct var citeturn5view1 | Social login, email verification, JWT, Redis, multi-tenancy citeturn5view1 | Auth uçları, token/refresh tasarımı, email flow yaklaşımı |
| 6 | RealWorld (Gin) | MIT citeturn6view4 | “2025 prod-stable deps” notu citeturn6view4 | CRUD/auth/pagination, RealWorld spec citeturn6view4 | REST pattern, endpoint tasarımı, modernizasyon checklist |
| 7 | RealWorld (Gin+sqlc) | MIT (badge) citeturn9view0 | Demo ve CoC var citeturn9view0 | sqlc ile type-safe SQL yaklaşımı citeturn9view0 | SQL-first mimari + sqlc yaklaşımı |
| 8 | DDD + CQRS örneği | MIT citeturn6view3 | Büyük topluluk, multi-tooling citeturn6view3 | DDD, clean arch, refactoring serisi citeturn6view3 | Domain boundaries, event-driven yaklaşım |
| 9 | Kubernetes service starter kit | Apache-2.0 (metinde) citeturn4view3 | Prod-grade “DDD data oriented” vurgusu citeturn3view4turn4view3 | K8s odaklı prod service template citeturn3view4 | K8s deploy rutini, Makefile, “idiomatic Go” baseline |
| 10 | Clean template | MIT (repo) citeturn4view1 | 509 commit citeturn4view1 | Migrations, metrics, testing, mocking badge seti citeturn4view1 | Klasörleme, integration-test compose, lints |
| 11 | Clean architecture örneği | (repo sayfası) citeturn3view7 | 10k+ star (genel) citeturn2search8 | Delivery/usecase/repo/models katmanları citeturn3view7 | Katman tasarımı, mockery yaklaşımı |
| 12 | Clean arch + Postgres/Redis/JWT/Swagger | MIT citeturn9view4 | Küçük ama net stack citeturn9view4 | Docker compose ile ayağa kaldırma citeturn9view4 | Minimal “full stack” örnek (JWT+Swagger) |
| 13 | Kratos project template | MIT citeturn11view1 | Latest release Dec 2025 citeturn11view1 | OpenAPI.yaml, wire, docker, microservice layout citeturn11view1 | OpenAPI-first + codegen disiplinleri |
| 14 | Microservice framework | MIT citeturn11view3 | Updated Jan 2026 (org sayfası) citeturn10search7 | Middleware (otel/prom), grpc/http, config kaynakları citeturn11view3 | Orta-ileri: microservice governance |
| 15 | Tek binary backend | MIT citeturn3view5 | “active development” uyarısı citeturn3view5 | SQLite + realtime, admin UI, auth citeturn3view5 | Hızlı prototip, fikir referansı; “çekirdek starter” yerine alternatif |
| 16 | Fiber clean boilerplate | Apache-2.0 citeturn12view0 | 2 commit (çok yeni/minimal) citeturn12view0 | JWT, Postgres, Redis, migrate, swagger, gosec vurgusu citeturn12view0 | Küçük repo; config/env patternleri |
| 17 | Multi-tenant API + API key dual auth | MIT citeturn6view2 | SECURITY.md, goreleaser, badges citeturn6view2 | Org isolation, API key + JWT, analytics, export sync/async citeturn6view2 | API key modeli + async export pattern |

**Yeniden kullanım notu (hukuki):** Lisansı görünmeyen/ belirsiz repolardan kod kopyalamak yerine “fikir/pattern” alın; permissive lisanslar (MIT/Apache-2.0) çoğu açık kaynak kullanım senaryosu için uygundur. citeturn20search6

## Akademik & sektör literatürü (2020–2026) — mHealth/fitness/habit, davranış değişimi

İstenen kapsam (fitness/habit/mHealth efficacy + behavior change) doğrultusunda, mümkün olduğunda Türkçe kaynaklar da dahil edilmiştir. Linkler aşağıda kod bloğunda.

### Kaynak listesi (linkler kod bloğunda)
```text
A1  https://www.jmir.org/2026/1/e73388
A2  https://pmc.ncbi.nlm.nih.gov/articles/PMC12900276/
A3  https://www.nature.com/articles/s41746-025-01827-4
A4  https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2023.1227443/full
A5  https://dergipark.org.tr/en/download/article-file/5193838
A6  https://beslenmevediyetdergisi.org/index.php/bdd/article/download/1716/1257
A7  https://dergipark.org.tr/tr/download/article-file/2814682
A8  https://dergipark.org.tr/tr/download/article-file/4494215
A9  https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
A10 https://owasp.org/API-Security/editions/2023/en/0x11-t10/
```

### Özet bulgular ve backend+mobil için uygulanabilir öneriler

- **Sürdürülebilirlik sorunu:** Telefon uygulamalarıyla fiziksel aktivite artırımı zamanla düşebiliyor; “adaptif müdahale” ve kişiye göre uyarlama yaklaşımı öneriliyor. citeturn13search0  
  **Uygulama önerisi:** Backend tarafında “kural motoru / segmentasyon” (ör. yeni başlayan vs düzenli) ve kişiselleştirilmiş bildirim/özet üretimini destekleyen event modeli kur.

- **Smartphone app’lerin yürüyüş davranışına etkisi:** Sistematik derlemeler yürüyüş davranışı, bazı psikolojik çıktılar üzerinde fayda raporlayabiliyor; ancak heterojenlik ve metodoloji farkları var. citeturn13search4  
  **Uygulama önerisi:** API tasarımında “ölçüm kalitesi” (timestamp, kaynak, confidence) alanlarını koy; analitik raporları “güven aralıkları” olmadan bile veri temizliği kurallarıyla üret.

- **Dijital davranış değişimi müdahaleleri:** BCT (Behavior Change Techniques) setlerinde en yaygın tekniklerin “feedback” ve “self-monitoring” olduğu ve retention’ın değiştiği raporlanıyor. citeturn13search5  
  **Uygulama önerisi:** MVP’de bile “self-monitoring” (log endpoints) + “feedback” (weekly summary endpoint) çekirdeğini kur.

- **Engagement ve teori/BCT ilişkisi:** Dijital sağlık uygulamalarında engagement zorluğu sık; davranış teorileri ve BCT’lerin engagement bileşenleriyle ilişkisini anlamak önemli. citeturn13search9  
  **Uygulama önerisi:** Backend event şeması “engagement analytics” üretmeye uygun olmalı (ör. session_count, streak_len, drop-off).

- **Türkiye odaklı bağlam:** Mobil fitness uygulaması kullanım sürekliliği üzerine Türkçe/Türkiye bağlamlı çalışma; kişiselleştirme, erişilebilirlik, etkileşim gibi faktörlerin önemini tartışıyor. citeturn13search6  
  **Uygulama önerisi:** API’de kullanıcı tercihleri (dil/saat dilimi/bildirim yoğunluğu) ve “erişilebilirlik ayarları” (reduced motion gibi) alanlarını modelle.

- **Türkiye’de mobil sağlıklı yaşam uygulaması geliştirme:** Geliştirme yaklaşımı ve kullanıcı ihtiyaçlarının önemini vurgulayan Türkçe kaynak. citeturn13search7  
  **Uygulama önerisi:** Repo’da “product decision log” ve “user story” dokümantasyonunu şablonla; GitHub’da değer artar.

- **Genç bireylerde mHealth kullanımı + fiziksel aktivite bağı:** Gençlerin mHealth kullanım tercihleri ve fiziksel aktivite düzeyi ilişkisini inceleyen Türkçe çalışma. citeturn13search3  
  **Uygulama önerisi:** “Genç kullanıcı” segmentine yönelik “gamification/badge” verilerini (non-sensitive) ayrı tabloda tut; analitik endpointleri kolaylaşır.

- **Dijital öz-takip pratikleri:** Öz-takip uygulayıcılarının pratiklerini inceleyen Türkçe çalışma; öz-takip davranışlarının sosyal faktörlerle ilişkisine bakıyor. citeturn13search14  
  **Uygulama önerisi:** Sosyal özellik ekleyeceksen (friend/leaderboard) ayrı bir modül yap; KVKK/GDPR riskini minimal olarak izole et.

## Teknik bileşenler (Go SaaS backend + mobil entegrasyon) — artı/eksi, kütüphaneler, örnekler

Aşağıda her bileşenin **neden gerekli olduğu**, **artı/eksi** ve **önerilen Go paketleri** ile birlikte “minimum üretim kalitesi” code snippet’leri var. Tüm paket linkleri ayrıca kod bloklarında.

### Önerilen paketler (link listesi)
```text
JWT            https://github.com/golang-jwt/jwt
Postgres       https://github.com/jackc/pgx
SQLC           https://github.com/sqlc-dev/sqlc
Migrations     https://github.com/golang-migrate/migrate
Router         https://github.com/go-chi/chi
OpenAPI codegen https://github.com/oapi-codegen/oapi-codegen
Redis client   https://github.com/redis/go-redis
Queue          https://github.com/hibiken/asynq
Metrics        https://github.com/prometheus/client_golang
Tracing        https://github.com/open-telemetry/opentelemetry-go
Lint           https://github.com/golangci/golangci-lint
Lint Action    https://github.com/golangci/golangci-lint-action
Setup Go       https://github.com/actions/setup-go
Load test      https://github.com/grafana/k6
OpenAPI Spec   https://spec.openapis.org/oas/v3.0.0.html
```

### Bileşen seçimi tablosu (pros/cons)

| Bileşen | Seçenek | Artılar | Eksiler | Öneri |
|---|---|---|---|---|
| Auth | JWT (access+refresh) | Mobilde hızlı, stateless, iyi ölçeklenir citeturn21search1turn16search0 | Token çalınırsa risk; refresh yönetimi şart | MVP’de JWT + refresh + revoke list |
| Auth | OAuth2 (Google/Apple) | UX iyi; parola yönetimini azaltır citeturn21search2 | Konfig karmaşık; provider bağımlılığı | “Advanced” |
| DB | Postgres + pgx | Yüksek performans, Postgres özellikleri citeturn16search1turn16search13 | SQL bilmek gerekir | Default |
| DB erişim | sqlc | Type-safe, SQL-first, hızlı citeturn16search2turn16search14 | Query dosyaları düzen ister | “Polished repo” için çok iyi |
| Migrations | golang-migrate | CLI+lib, yaygın citeturn16search3turn16search19 | CI/CD’de dikkat | Default |
| Cache | Redis + go-redis | Yaygın, stabil, dokümanlı citeturn17search2turn17search14 | Yanlış TTL/eviction tasarımı risk | Default |
| Queue | Asynq | Redis-backed, worker modeli citeturn17search3turn17search15 | Redis bağımlılığı | MVP+ |
| API | REST + OpenAPI | Mobil client üretimi, kontrat netliği citeturn19search3turn17search1 | Spec disiplini ister | OpenAPI-first önerilir |
| Rate limit | Token bucket / middleware | Abuse azaltır; multi-tenant fair-use | Edge-case tasarımı ister | MVP’de basit global + per-tenant |
| Observability | Prometheus | Hafif metrics citeturn18search0turn18search15 | Dashboard ister | Metrics endpoint + örnek grafana dashboard |
| Observability | OpenTelemetry | Trace+metric+log ekosistemi citeturn18search4 | Overhead/konfig | Advanced / opsiyonel |
| Deploy | Docker | Standardizasyon citeturn19search1turn19search5 | Image güvenliği | Multi-stage + minimal image |
| Deploy | Kubernetes | Ölçek & rollout citeturn19search8turn19search4turn19search0 | Ops yükü | K8s manifest örnekleri “opsiyonel” |

### Code snippets (çekirdek parçalar)

**JWT üretimi + doğrulama (golang-jwt/jwt/v5)** citeturn16search0turn21search1
```go
// auth/jwt.go
package auth

import (
  "time"
  "github.com/golang-jwt/jwt/v5"
)

type Claims struct {
  UserID  string `json:"uid"`
  Tenant  string `json:"tid"`
  Roles   []string `json:"roles"`
  jwt.RegisteredClaims
}

func SignAccess(secret []byte, uid, tid string, roles []string, ttl time.Duration) (string, error) {
  c := Claims{
    UserID: uid,
    Tenant: tid,
    Roles:  roles,
    RegisteredClaims: jwt.RegisteredClaims{
      ExpiresAt: jwt.NewNumericDate(time.Now().Add(ttl)),
      IssuedAt:  jwt.NewNumericDate(time.Now()),
    },
  }
  t := jwt.NewWithClaims(jwt.SigningMethodHS256, c)
  return t.SignedString(secret)
}
```

**Password hashing (OWASP önerileriyle uyumlu: bcrypt/Argon2 yaklaşımı)** citeturn21search0turn15search1  
_Not: Parametreler ortamınıza göre ayarlanır; repo’da “security rationale” dokümanı koymak fark yaratır._
```go
// auth/password.go
package auth

import "golang.org/x/crypto/bcrypt"

func HashPassword(pw string) (string, error) {
  b, err := bcrypt.GenerateFromPassword([]byte(pw), bcrypt.DefaultCost)
  return string(b), err
}

func CheckPassword(hash, pw string) error {
  return bcrypt.CompareHashAndPassword([]byte(hash), []byte(pw))
}
```

**Postgres bağlantısı (pgxpool)** citeturn16search1
```go
// db/db.go
package db

import (
  "context"
  "github.com/jackc/pgx/v5/pgxpool"
)

func NewPool(ctx context.Context, dsn string) (*pgxpool.Pool, error) {
  cfg, err := pgxpool.ParseConfig(dsn)
  if err != nil { return nil, err }
  // cfg.MaxConns = 20 // örnek
  return pgxpool.NewWithConfig(ctx, cfg)
}
```

**Migration çalıştırma (golang-migrate)** citeturn16search3turn16search11
```bash
migrate -path ./migrations -database "$DATABASE_URL" up
```

**REST handler (chi) + JSON + auth middleware** citeturn17search0turn17search8
```go
// api/router.go
r := chi.NewRouter()
r.Get("/healthz", healthHandler)

r.Route("/v1", func(r chi.Router) {
  r.Post("/auth/login", loginHandler)
  r.Group(func(r chi.Router) {
    r.Use(AuthMiddleware) // JWT validate + tenant context
    r.Get("/me", meHandler)
    r.Get("/tenants/{tenantId}/usage", usageHandler)
  })
})
```

**Dockerfile (multi-stage best practice)** citeturn19search1turn19search5
```dockerfile
# build stage
FROM golang:1.24 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/app ./cmd/api

# runtime stage
FROM gcr.io/distroless/static:nonroot
COPY --from=build /out/app /app
USER nonroot:nonroot
ENTRYPOINT ["/app"]
```

**docker-compose (api + postgres + redis + worker)**  
```yaml
services:
  api:
    build: .
    environment:
      - DATABASE_URL=postgres://app:app@db:5432/app?sslmode=disable
      - REDIS_ADDR=redis:6379
      - JWT_SECRET=change-me
    ports: ["8080:8080"]
    depends_on: [db, redis]

  worker:
    build: .
    command: ["/app", "--mode=worker"]
    environment:
      - DATABASE_URL=postgres://app:app@db:5432/app?sslmode=disable
      - REDIS_ADDR=redis:6379
    depends_on: [db, redis]

  db:
    image: postgres:16
    environment:
      - POSTGRES_USER=app
      - POSTGRES_PASSWORD=app
      - POSTGRES_DB=app
    ports: ["5432:5432"]

  redis:
    image: redis:7
    ports: ["6379:6379"]
```

## Güvenlik & gizlilik (KVKK/GDPR) — checklist ve secure defaults

Bu bölümde amaç: repo’yu “gerçek dünyada kullanılabilir” kılmak. Hem KVKK hem GDPR için **minimal uyum checklist** ve API güvenliği için OWASP referansı.

### KVKK/GDPR linkleri (kod bloğu)
```text
KVKK Aydınlatma Yükümlülüğü  https://www.kvkk.gov.tr/Icerik/2033/Aydinlatma-Yukumlulugu-
KVKK Aydınlatma Rehberi PDF  https://kvkk.gov.tr/SharedFolderServer/CMSFiles/a569a068-c079-4189-b134-f57bc727af7d.pdf
GDPR Legal Text (EU)         https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng
GDPR Art.5 (özet)            https://gdpr-info.eu/art-5-gdpr/
OWASP API Top 10 (2023)      https://owasp.org/API-Security/editions/2023/en/0x11-t10/
NIST 800-63B-4               https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-63B-4.pdf
OWASP Password Storage       https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
OWASP TLS Cheat Sheet        https://cheatsheetseries.owasp.org/cheatsheets/Transport_Layer_Security_Cheat_Sheet.html
```

### Uyum checklist (uygulanabilir)
- **Veri sınıflandırma:**  
  - PII: email, isim, cihaz id (varsa)  
  - Sağlık/aktivite metrikleri (domain’e göre hassas olabilir)  
  - Telemetri/analytics (anonimleştirilebilir)  
- **Aydınlatma metni alanları:** veri sorumlusu kimliği, amaç, aktarım, yöntem/hukuki sebep, haklar. citeturn15search2turn15search14  
- **GDPR temel ilkeler:** amaçla sınırlılık, minimizasyon, doğruluk, saklama sınırı, bütünlük/gizlilik. citeturn15search7turn15search3  
- **Secure defaults (API):**  
  - Varsayılan “deny by default”: yetkisiz request 401/403  
  - Rate limit + brute force koruması (login endpoint)  
  - Token TTL kısa + refresh rotation (MVP+)  
  - TLS zorunlu (prod) citeturn21search3  
- **OWASP API Top 10 2023** risklerine mapping: Broken object authorization, excessive data exposure, security misconfig vb. citeturn15search4  
- **Secrets yönetimi:** GitHub Actions secrets ile; repo’ya anahtar koyma. citeturn20search0turn20search12  

### Open-source repo’da API key/secret yönetimi
- `.env.example` ver; gerçek `.env` ignore.  
- CI’da deployment secret’larını GitHub Secrets ile yönet. citeturn20search4turn20search0  
- README’ye “asla production secret commit etmeyin” bölümü ekle. (Repo kalitesi artar.)

## Mimari & klasör yapısı, ER şema, mermaid diyagramlar, ölçeklenebilirlik

### Katmanlı mimari (api/service/repo/models)
Bu yapı; test edilebilirlik ve “domain değişse bile” çekirdeğin bozulmamasını sağlar (özellikle yeni mobil proje domain’i belirsizken kritik).

Önerilen klasör:
```text
cmd/
  api/        # main (http server)
  worker/     # async jobs
internal/
  api/        # http handlers, middleware, request/response DTOs
  service/    # business logic (usecases)
  repo/       # DB access layer (sqlc/pgx) + cache
  model/      # domain models (tenant, user, modules)
  observability/ # metrics, tracing, logging setup
  config/     # viper/env config loader
migrations/
openapi/
  openapi.yaml
docs/
  architecture.md
  security.md
  runbooks.md
```

### ER şeması (çekirdek SaaS + örnek “tracking” modülü)
FitTrack olmadığı için domain tabloları “tracking_*” olarak örneklenir (habit/workout gibi modüller sizin yeni projenize göre değiştirilebilir).

```mermaid
erDiagram
  TENANT ||--o{ MEMBERSHIP : has
  USER ||--o{ MEMBERSHIP : belongs
  USER ||--o{ REFRESH_TOKEN : owns
  TENANT ||--o{ API_KEY : issues
  TENANT ||--o{ AUDIT_LOG : emits
  USER ||--o{ AUDIT_LOG : actor

  USER ||--o{ TRACKING_EVENT : produces
  TENANT ||--o{ TRACKING_EVENT : scope

  USER {
    uuid id
    text email
    text password_hash
    timestamptz created_at
  }
  TENANT {
    uuid id
    text name
    text plan
    timestamptz created_at
  }
  MEMBERSHIP {
    uuid id
    uuid tenant_id
    uuid user_id
    text role
  }
  REFRESH_TOKEN {
    uuid id
    uuid user_id
    text token_hash
    timestamptz expires_at
    bool revoked
  }
  API_KEY {
    uuid id
    uuid tenant_id
    text key_hash
    text name
    timestamptz created_at
    timestamptz last_used_at
  }
  AUDIT_LOG {
    uuid id
    uuid tenant_id
    uuid actor_user_id
    text action
    jsonb metadata
    timestamptz at
  }
  TRACKING_EVENT {
    uuid id
    uuid tenant_id
    uuid user_id
    text type
    jsonb payload
    timestamptz at
  }
```

### Mimari ve deployment diyagramı (mermaid)
```mermaid
flowchart TB
  Mobile[Flutter Mobile App] -->|HTTPS REST + OpenAPI| API[Go API Service]
  API --> PG[(Postgres)]
  API --> R[(Redis Cache)]
  API --> Q[Asynq Enqueue]
  Worker[Go Worker] --> Q
  Worker --> PG
  API --> Metrics[/Prometheus metrics endpoint/]
  API --> Trace[OpenTelemetry exporter]
  Metrics --> Graf[Grafana]
```

### Ölçeklenebilirlik notları
- **Stateless API pod’ları**: K8s Deployment ile yatay ölçek. citeturn19search8  
- **Stateful bileşenler**: Postgres/Redis managed (RDS/Cloud SQL/Elasticache) önerilir.  
- **Ingress**: K8s Ingress konsepti ve controller gereksinimi. citeturn19search0turn19search12  
- **Rate limit**: tenant bazlı kotalar + global limit.

## Özellik listesi (MVP + advanced), endpointler, OpenAPI kontratı ve Flutter entegrasyonu

### MVP (4–6 hafta hedefli)
**MVP hedefi:** “Bir mobil uygulamayı güvenli şekilde bağla, durum izle, logla, raporla.”

- Auth: register/login/refresh/logout
- Tenant: create tenant, invite user, roles
- API key: create/revoke/list (server-to-server veya plugin kullanımı için)
- Tracking module: event ingest + basic aggregation endpoints
- Observability: /metrics + structured logging
- Admin: swagger/openapi docs

### Advanced (sonraki faz)
- OAuth2 social login (Google/Apple)
- 2FA
- Billing: Stripe webhooks + plan enforcement (ref: StarterSaaS API) citeturn3view2
- Background jobs: daily summaries, exports (ref: ChatLogger async export pattern) citeturn5view5turn6view2
- Audit log + anomaly detection (rate spikes)

### Endpoint seti (öneri)
```text
POST   /v1/auth/register
POST   /v1/auth/login
POST   /v1/auth/refresh
POST   /v1/auth/logout

GET    /v1/me
PATCH  /v1/me

POST   /v1/tenants
GET    /v1/tenants
POST   /v1/tenants/{tenantId}/invites
GET    /v1/tenants/{tenantId}/members

POST   /v1/tenants/{tenantId}/apikeys
GET    /v1/tenants/{tenantId}/apikeys
DELETE /v1/tenants/{tenantId}/apikeys/{keyId}

POST   /v1/tenants/{tenantId}/events
GET    /v1/tenants/{tenantId}/reports/weekly
GET    /v1/tenants/{tenantId}/reports/retention

GET    /healthz
GET    /metrics
```

### OpenAPI snippet (örnek)
OpenAPI; dili bağımsız bir API tanımıdır ve client üretimi/test/dokümantasyon üretimini kolaylaştırır. citeturn19search3turn19search11
```yaml
openapi: 3.0.0
info:
  title: Mobile SaaS Backend
  version: 0.1.0
paths:
  /v1/auth/login:
    post:
      summary: Login
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              required: [email, password]
              properties:
                email: { type: string, format: email }
                password: { type: string, minLength: 8 }
      responses:
        "200":
          description: Tokens
          content:
            application/json:
              schema:
                type: object
                properties:
                  accessToken: { type: string }
                  refreshToken: { type: string }
```

### Flutter entegrasyon notları
- OpenAPI-first iseniz Flutter tarafında **generated client** (dio tabanlı) veya sizin yazdığınız repository katmanına “typed DTO” üretimi yapılabilir; backend tarafında oapi-codegen ile server stub ve modeller üretmek boilerplate’i azaltır. citeturn17search1  
- Mobilde offline-first: mobil uygulamada local DB, backend’de “incremental sync” uçları (advanced).  
- Auth: access token kısa TTL; refresh token güvenli saklama (mobil secure storage).

## Open-source stratejisi: lisans, repo hijyeni, şablonlar, README, Actions

### Lisans önerisi
Projenin “Mark Zuckerberg would use” seviyesinde benimsenmesi için **permissive** lisans çoğunlukla daha uygundur (MIT veya Apache-2.0). Choose a License, MIT’in basit ve yaygın olduğunu; Apache-2.0’ın ek patent hükümleri içerdiğini gösterir. citeturn20search6  
**Öneri:** Apache-2.0 (kurumsal benimseme + patent dili) veya MIT (maksimum basitlik). (Kişisel tercih: Apache-2.0)

### Repo standart dosyaları (GitHub best practice)
Issue/PR template’leri ile kalite standardizasyonu önerilir. citeturn20search1turn20search9  
Secrets’in GitHub Actions içinde güvenli yönetimi resmi dokümanla tanımlanır. citeturn20search0turn20search4  

Önerilen `.github/`:
```text
.github/
  ISSUE_TEMPLATE/
    bug_report.yml
    feature_request.yml
  PULL_REQUEST_TEMPLATE.md
  workflows/
    ci.yml
    release.yml
CODE_OF_CONDUCT.md
CONTRIBUTING.md
SECURITY.md
README.md
```

### README skeleton (standout için)
```text
# <ProjectName>
Production-ready Go SaaS backend starter for mobile apps.

## Features
- Auth (JWT + refresh), Multi-tenant (optional), Postgres, Redis
- OpenAPI-first + codegen
- Observability: Prometheus metrics + optional OpenTelemetry
- Background jobs: queue + worker
- Docker + optional Kubernetes manifests

## Quickstart
docker-compose up -d
make migrate-up
make run

## API Docs
- openapi/openapi.yaml
- Swagger UI (optional)

## Contributing
## Security
## License
```

## Test stratejisi (unit, integration, contract, Postman, mocking, load)

### Test katmanları
- **Unit**: service katmanı (business rules)  
- **Integration**: repo katmanı (Postgres + Redis) — docker-compose test env  
- **Contract tests**: OpenAPI spec’e göre (response schema)  
- **Postman collection**: smoke test / regression
- **Load testing**: k6 ile baseline throughput/latency hedefleri

k6; modern bir yük testi aracı ve CI entegrasyonu örnekleri mevcut. citeturn18search1turn18search17

Örnek k6 test (çok kısa):
```js
import http from 'k6/http';
import { check } from 'k6';

export default function () {
  const res = http.get('http://localhost:8080/healthz');
  check(res, { 'status is 200': r => r.status === 200 });
}
```

## CI/CD ve deploy örnekleri (GitHub Actions + Docker + Kubernetes)

### GitHub Actions: Go lint + test + build
Go için setup-go önerilen way; resmi action mevcut. citeturn19search2turn19search10  
golangci-lint; paralel çalışır, cache destekler. citeturn18search2turn18search6

```yaml
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with:
          go-version: "1.24.x"
          cache: true
      - name: Lint
        uses: golangci/golangci-lint-action@v6
        with:
          version: v2.7.1
      - name: Test
        run: go test ./... -race -coverprofile=coverage.out
      - name: Build
        run: go build ./cmd/api
```

### Docker build best practices
Multi-stage build ve gereksiz paket kurmama gibi best practice’ler Docker dokümantasyonunda özetlenir. citeturn19search1turn19search5

### Kubernetes manifest örnekleri (deployment + service + ingress)
K8s Deployments ve Services resmi dokümantasyonda tanımlıdır. citeturn19search8turn19search4  
Ingress konsepti ve controller ihtiyacı ayrıca belirtilir. citeturn19search0turn19search16

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 3
  selector:
    matchLabels: { app: api }
  template:
    metadata:
      labels: { app: api }
    spec:
      containers:
        - name: api
          image: ghcr.io/<you>/<project>:0.1.0
          ports: [{ containerPort: 8080 }]
          env:
            - name: DATABASE_URL
              valueFrom: { secretKeyRef: { name: api-secrets, key: database_url } }
---
apiVersion: v1
kind: Service
metadata:
  name: api-svc
spec:
  selector: { app: api }
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-ing
spec:
  ingressClassName: nginx
  rules:
    - host: api.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 80
```

## Yol haritası ve zaman çizelgesi (MVP 4–6 hafta) — sprint bazlı

### Sprint planı (öneri)
- **Sprint 1 (Hafta 1–2):** OpenAPI skeleton + auth + Postgres bağlantı + migrations + basic CI
- **Sprint 2 (Hafta 2–3):** Tenant/membership + RBAC + rate limiting + audit log
- **Sprint 3 (Hafta 3–4):** Tracking module + basic reports + Redis cache
- **Sprint 4 (Hafta 4–5):** Queue/worker + async job + export/report
- **Sprint 5 (Hafta 5–6):** Observability (Prometheus) + load test baseline (k6) + docs polishing

### Mermaid Gantt
```mermaid
gantt
  title Go SaaS Backend MVP (4-6 hafta)
  dateFormat  YYYY-MM-DD

  section Sprint 1
  OpenAPI + Router + CI         :a1, 2026-03-02, 10d
  Auth (JWT+refresh) + DB base  :a2, 2026-03-02, 10d

  section Sprint 2
  Tenant + RBAC + Audit         :b1, 2026-03-12, 7d
  Rate limiting + Security base :b2, 2026-03-12, 7d

  section Sprint 3
  Tracking module + Reports     :c1, 2026-03-19, 7d
  Redis cache                   :c2, 2026-03-19, 7d

  section Sprint 4
  Queue + Worker + Jobs         :d1, 2026-03-26, 7d
  Observability + k6 baseline   :d2, 2026-03-26, 7d

  section Sprint 5
  Docs + Release polish         :e1, 2026-04-02, 7d
```

## İsim & branding — 12 öneri (domain: uygunluk belirtilmemiş)

Aşağıdaki isimler “backend starter / SaaS kit / mobile API” çağrışımı yapacak şekilde seçildi.

| İsim | Dil | Rasyonel | Domain |
|---|---|---|---|
| OrbitSaaS | EN | ölçek + “yörünge/çevreleyen platform” hissi | uygunluk belirtilmemiş |
| TenantForge | EN | multi-tenant + üretim (forge) | uygunluk belirtilmemiş |
| PulseAPI | EN | metrik/aktivite odaklı API | uygunluk belirtilmemiş |
| AtlasBackend | EN | “harita/omurga” gibi temel sistem | uygunluk belirtilmemiş |
| Kovan | TR | çok kiracılı (hive) çağrışımı | uygunluk belirtilmemiş |
| Omurga | TR | mobilin arkasındaki temel sistem | uygunluk belirtilmemiş |
| VeriKöprü | TR | mobil ↔ backend köprüsü | uygunluk belirtilmemiş |
| ModülSaaS | TR | modüler mimari vurgusu | uygunluk belirtilmemiş |
| ShipFastGo | EN | hızlı sevk/CI/CD hazır | uygunluk belirtilmemiş |
| CobaltKit | EN | teknik/metallic brandable | uygunluk belirtilmemiş |
| NimbusCore | EN | cloud-ready çekirdek | uygunluk belirtilmemiş |
| TrackMesh | EN | event/metric tracking odaklı | uygunluk belirtilmemiş |

## Son öneriler: Neden Go + Postgres + Redis, riskler, “standout repo” checklist’i

### Neden bu stack?
- **Go**: servis yazımında sade concurrency modeli; deploy kolaylığı; template ekosistemi güçlü (Kratos, clean templates, service kits). citeturn11view3turn4view1turn3view4  
- **Postgres**: çok amaçlı, ilişkisel model ve raporlama için güçlü; pgx performans avantajı sunar. citeturn16search1  
- **Redis**: cache + queue altyapısında pratik; Asynq ile worker modeli kolaylaşır. citeturn17search3turn17search2  

### Başlıca riskler ve mitigasyon
- **Auth hataları / token güvenliği:** OWASP API Top 10 2023 risklerine göre object-level auth ve data exposure sık hata; middleware + policy testleri şart. citeturn15search4  
- **Secret sızıntısı:** GitHub Secrets resmi mekanizmasıyla yönet; repo’ya key koyma. citeturn20search0turn20search12  
- **Migrations drift:** CI’da migrate + smoke test; docker-compose ile “tek komut” local setup. citeturn16search3  
- **Observability eksikliği:** en az Prometheus metrics endpoint + temel dashboard. citeturn18search15  

### “Mark Zuckerberg would use” seviyesine çıkaran polish checklist
1) **One-command dev:** `docker-compose up` + `make migrate-up` + `make run`  
2) **OpenAPI-first:** tek kaynak `openapi.yaml`, oapi-codegen ile stub üretimi citeturn17search1  
3) **Demo:** public sample tenant + seed script + Postman collection  
4) **Metrics:** /metrics + örnek Grafana dashboard JSON  
5) **Docs:** architecture.md + security.md + threat model + KVKK/GDPR notları citeturn15search2turn15search7  
6) **Testing:** unit + integration + contract + k6 baseline citeturn18search1turn18search21  
7) **Release:** tag’lenmiş versiyonlar + changelog + (opsiyonel) GoReleaser citeturn20search3turn20search7  

