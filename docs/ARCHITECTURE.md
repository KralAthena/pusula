# Pusula – Mimari ve veri akışı

## Genel akış

1. Kullanıcı giriş yapar → Go API `POST /v1/auth/login` → JWT + `tenantId`, `userId` döner; Flutter bunları saklar.
2. Home açılınca Flutter `GET /v1/tenants/:id/balance` ve `GET /v1/tenants/:id/transactions` çağırır (Bearer token ile).
3. Harcama eklenince Flutter `POST /v1/tenants/:id/events` (type: EXPENSE, payload: amount, category) gönderir; ardından Socket’e `new_transaction` emit eder.
4. Node Socket `new_transaction` alır → `transaction_broadcast` ile tüm istemcilere yayınlar; Flutter SnackBar gösterir.
5. Analytics’te Flutter, işlem listesini (veya istatistikleri) Python AI’a gönderir; `feedback` ve `risk_level` alır.

## Endpoint listesi (Go)

| Method | Path | Auth | Açıklama |
|--------|------|------|----------|
| GET | /v1 | Hayır | Servis bilgisi |
| POST | /v1/auth/login | Hayır | Login; döner: accessToken, refreshToken, userId, tenantId |
| GET | /v1/tenants/:id/balance | Bearer | Bakiye (başlangıç - tüm giderler) |
| GET | /v1/tenants/:id/transactions | Bearer | Son 50 işlem (yeni → eski) |
| POST | /v1/tenants/:id/events | Bearer | Event kaydı (type: EXPENSE, payload: amount, category) |

## Socket event’leri (Node)

- **İstemci → Sunucu:** `new_transaction` — payload: `{ user, amount, type }`
- **Sunucu → İstemci:** `transaction_broadcast` — aynı payload; tüm bağlı istemcilere gönderilir

## Python AI

- **POST** `http://localhost:8000/analyze_spending` — body: `{ user_id, expenses: [ { category, amount } ] }` → `{ feedback, risk_level }`
