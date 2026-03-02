# Pusula – Backend Tarafında Yapılacaklar

Flutter uygulaması şu üç servise bağlanıyor. Sen sadece bunları bu spec’e göre yazacaksın.

---

## 1. Go API (port 8080, base path: `/v1`)

Adres: `http://localhost:8080/v1` (Android emulator’dan `10.0.2.2:8080`)

### 1.1 Login

**İstek (Flutter’dan gelen):**

- **Method:** `POST`
- **Path:** `/v1/auth/login`
- **Body (JSON):**
  ```json
  {
    "email": "admin@pusula.com",
    "password": "123123123"
  }
  ```

**Senin döndürmen gereken (JSON):**

- **200:** Başarılı
  ```json
  {
    "accessToken": "jwt_access_token_buraya",
    "refreshToken": "jwt_refresh_token_buraya"
  }
  ```
- **401:** Hatalı email/şifre (Flutter hata mesajı gösterir)

**Not:** Flutter, token’ları alıp saklıyor. Sonraki isteklerde header’da gönderiyor:  
`Authorization: Bearer <accessToken>`

---

### 1.2 Harcama kaydı (Event)

**İstek (Flutter’dan gelen):**

- **Method:** `POST`
- **Path:** `/v1/tenants/{tenantId}/events`  
  Örnek: `/v1/tenants/00000000-0000-0000-0000-000000000000/events`
- **Header:** `Authorization: Bearer <accessToken>`
- **Body (JSON):**
  ```json
  {
    "type": "EXPENSE",
    "payload": {
      "amount": 25.50,
      "category": "General"
    }
  }
  ```

**Senin yapman gereken:**

- Bu event’i kaydet (Postgres / Redis veya ne kullanıyorsan).
- **200** veya **201** dön (body boş veya basit `{ "ok": true }` yeterli).
- **401** dönersen Flutter tarafında hata alır (ileride token refresh eklenebilir).

**Özet:** Bir tane `POST /v1/auth/login`, bir tane `POST /v1/tenants/:tenantId/events` endpoint’i yazman yeterli.

---

## 2. Node.js Socket (port 3000)

Adres: `http://localhost:3000` (Socket.IO)

### 2.1 Flutter’ın yaptığı

- Bağlanıyor: `io(baseUrl, { transports: ['websocket'], autoConnect: true })`
- Dinliyor: `socket.on('transaction_broadcast', (data) => ...)`
- Gönderiyor: Harcama kaydı sonrası  
  `socket.emit('new_transaction', { user: "Alex", amount: 25.50, type: "EXPENSE" })`

### 2.2 Senin yapman gereken

- **Socket.IO** sunucusu kur (port **3000**).
- İstemci `new_transaction` event’i gönderdiğinde:
  - Bu veriyi al.
  - Tüm (veya ilgili) bağlı istemcilere **`transaction_broadcast`** event’i ile yayınla.
- Flutter, `transaction_broadcast` ile gelen `data`’yı kullanıyor; içinde en az `amount` olmalı (SnackBar’da “Biri X harcadı!” yazıyor).

**Örnek (Node):**

- `socket.on('new_transaction', (data) => io.emit('transaction_broadcast', data));`  
  veya `broadcast` kullanarak gönderebilirsin.

**Özet:**  
1) Socket.IO server 3000’de.  
2) `new_transaction` dinle.  
3) Gelen payload’u `transaction_broadcast` ile herkese gönder.

---

## 3. Python AI (port 8000) – İsteğe bağlı

Adres: `http://localhost:8000`

### 3.1 Flutter’ın yaptığı

- **Method:** `POST`
- **Path:** `http://localhost:8000/analyze_spending`  
  (Android emulator’da `10.0.2.2:8000`, iOS’ta `127.0.0.1:8000`)
- **Body (JSON):** (şu an mock; ileride gerçek harcama listesi de bağlanabilir)
  ```json
  {
    "user_id": "00000000-0000-0000-0000-000000000000",
    "expenses": [
      { "category": "Food", "amount": 1500 },
      { "category": "Electronics", "amount": 300 },
      { "category": "Rent", "amount": 2500 }
    ]
  }
  ```

### 3.2 Senin döndürmen gereken (JSON)

- **200:**
  ```json
  {
    "feedback": "Kullanıcıya gösterilecek analiz metni (Türkçe/İngilizce).",
    "risk_level": "High"
  }
  ```
  veya `"Low"` / `"Medium"` gibi. Flutter `risk_level` ve `feedback` alanlarını kullanıyor.

**Özet:** Bir tane `POST /analyze_spending` endpoint’i; request body’de `user_id` ve `expenses` var, response’da `feedback` ve `risk_level` string olacak.

Bu servis yoksa Flutter zaten “AI Servisi şu an ulaşılamıyor” mesajını gösteriyor; yani opsiyonel.

---

## Özet tablo

| Servis    | Port | Yapman gereken |
|----------|------|-----------------|
| **Go API** | 8080 | `POST /v1/auth/login` (email, password → accessToken, refreshToken); `POST /v1/tenants/:id/events` (type, payload → kaydet, 200/201). İsteklerde `Authorization: Bearer` kabul et. |
| **Node Socket** | 3000 | Socket.IO server; `new_transaction` al → `transaction_broadcast` ile yayınla. |
| **Python AI** | 8000 | `POST /analyze_spending` (user_id, expenses → feedback, risk_level). İsteğe bağlı. |

Önce **Go** (login + event) ve **Node** (socket) ile başlaman yeterli; uygulama giriş yapıp harcama ekleyip canlı bildirimi görebilir. AI’ı sonra ekleyebilirsin.
