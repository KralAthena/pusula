## Pusula Katkı Rehberi

Öncelikle ilginiz için teşekkürler! Bu doküman, Pusula projesine nasıl katkı sağlayabileceğinizi özetler.

---

### 1. Başlamadan önce

- Projenin genel mimarisi ve teknolojileri için ana `README.md` dosyasını okuyun.
- Açmak istediğiniz konu (bug/feature) ile ilgili mevcut bir **issue** var mı kontrol edin.
- Yeni bir öneriniz varsa önce kısa bir tartışma başlatmak için issue açmanız tercih edilir.

---

### 2. Issue ve branch süreci

- **Issue açarken:**
  - Kısa ama açıklayıcı bir başlık yazın.
  - Beklenen davranış, mevcut davranış ve yeniden üretme adımlarını ekleyin.
  - Gerekirse ekran görüntüsü / log paylaşın.

- **Branch isimlendirme:**
  - Özellik: `feature/<kisa-ozet>`
  - Hata düzeltme: `bugfix/<kisa-ozet>`
  - Diğer işler (refactor, docs, chore): `chore/<kisa-ozet>`

Örnekler:

```text
feature/add-recurring-transactions
bugfix/fix-socket-reconnect
chore/update-readme
```

---

### 3. Geliştirme ortamı

#### Flutter (Client)

- Gerekli kurulum için: [Flutter dokümanları](https://docs.flutter.dev/)
- Komutlar:

```bash
flutter pub get
flutter run
flutter test
dart format --set-exit-on-changed .
```

- Kod yapısı:
  - `lib/core`: tema, ortak widget'lar, yardımcı fonksiyonlar
  - `lib/features`: her ekran/özellik için ayrı modül (örn. `transactions`, `statistics`, `home` vb.)
  - Yeni bir özellik eklerken mevcut `features` yapısını takip edin.

#### Backend (Go, Node, Python)

- Docker ile çalışmak için kök dizinde:

```bash
cp .env.example .env   # Env değişkenlerini ihtiyaçlarınıza göre güncelleyin
docker compose up -d
```

- Go API:

```bash
cd backend/go-api
go test ./...
go fmt ./...
```

- Node Socket:

```bash
cd backend/node-socket
npm ci
npm run lint    # varsa
npm test        # varsa
```

- Python AI:

```bash
cd backend/python-ai
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python -m pytest -v
```

---

### 4. Kod stili ve kalite

- **Genel:**
  - Yeni eklediğiniz kod, mevcut stil ile tutarlı olmalı.
  - Gereksiz yorumlar ve kullanılmayan import’lardan kaçının.

- **Flutter/Dart:**
  - `flutter_lints` uyarılarını dikkate alın.
  - `dart format` ile formatlayın.

- **Go:**
  - `go fmt` ve mümkünse `golangci-lint` gibi araçlar kullanın.

- **Node:**
  - Projede tanımlı ESLint/Prettier kurallarını çalıştırın (varsa `npm run lint`).

- **Python:**
  - `black`, `flake8` veya mevcut linter ayarlarını kullanın.

---

### 5. Pull Request (PR) açma

- PR başlığı açık ve net olmalı (örn. `feat: add transaction statistics screen`).
- PR açıklamasında:
  - Yapılan değişiklikleri kısa maddeler halinde özetleyin.
  - İlgili issue numarasını ekleyin (örn. `Closes #12`).
  - Gerekliyse ekran görüntüsü veya GIF ekleyin.
- PR göndermeden önce:
  - Tüm testlerin geçtiğinden emin olun.
  - Linter/format komutlarını çalıştırın.

---

### 6. Güvenlik ve gizlilik

- **Kesinlikle commit etmeyin:**
  - Gerçek API anahtarları
  - Üretim veritabanı bağlantı bilgileri
  - Gerçek kullanıcı verileri
- `.env`, `.env.*` ve benzeri dosyalar `.gitignore` ile zaten koruma altındadır; yenilerini de bu dosyaya eklemeyi unutmayın.

---

### 7. Lisans ve telif

Projede kullanılacak lisans repo köküne `LICENSE` dosyası olarak eklendiğinde, katkılarınız o lisans kapsamında değerlendirilecektir. PR göndererek, kendi katkılarınız için bu lisansa uyum göstermiş olursunuz.

---

Her türlü soru, öneri veya geri bildirim için issue açmaktan çekinmeyin. İyi katkılar! 🚀

