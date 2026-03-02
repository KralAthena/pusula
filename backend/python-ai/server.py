"""
Pusula AI - Harcama analizi servisi (port 8000).
Flutter'dan POST /analyze_spending ile çağrılır.
Kategori dağılımı, risk seviyesi ve kişiselleştirilmiş öneriler döner.
"""
import os
import time
from collections import defaultdict
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)

PORT = int(os.environ.get("PORT", 8000))
CORS_ORIGINS = os.environ.get("CORS_ORIGINS", "*")
if CORS_ORIGINS and CORS_ORIGINS.strip() != "*":
    origins = [s.strip() for s in CORS_ORIGINS.split(",") if s.strip()]
    CORS(app, origins=origins)
else:
    CORS(app)

# Risk eşikleri: [medium_threshold, high_threshold] - env: RISK_THRESHOLDS=2500,5000
_thresholds_env = os.environ.get("RISK_THRESHOLDS", "2500,5000")
try:
    _parts = _thresholds_env.split(",")
    RISK_MEDIUM = float(_parts[0].strip()) if len(_parts) > 0 else 2500.0
    RISK_HIGH = float(_parts[1].strip()) if len(_parts) > 1 else 5000.0
except (ValueError, IndexError):
    RISK_MEDIUM, RISK_HIGH = 2500.0, 5000.0

CATEGORY_TARGETS = {
    "Food": 20,
    "Transport": 15,
    "Rent": 35,
    "Entertainment": 10,
    "Send": 5,
    "Receive": 0,
    "General": 15,
}


def _normalize_expenses(expenses):
    """Validate and normalize expenses list. Each item: amount (number), category (string), date optional."""
    out = []
    for e in expenses if isinstance(expenses, list) else []:
        if not isinstance(e, dict):
            continue
        try:
            amount = float(e.get("amount", 0))
        except (TypeError, ValueError):
            amount = 0.0
        category = e.get("category")
        if not isinstance(category, str):
            category = "General"
        out.append({"amount": amount, "category": category, "date": e.get("date")})
    return out


def analyze(expenses):
    """
    Harcama listesine göre risk, özet, kategori dağılımı ve öneriler üretir.
    Returns: (feedback, risk_level, category_breakdown, tips)
    """
    if not expenses:
        return (
            "Henüz harcama kaydı yok. İşlem ekledikçe burada akıllı analiz ve öneriler göreceksiniz.",
            "Low",
            [],
            ["İlk harcamanızı ekleyin; size özel tavsiyeler oluşturayım."],
        )

    total = sum(e["amount"] for e in expenses)
    by_category = defaultdict(float)
    for e in expenses:
        by_category[e["category"]] += e["amount"]

    category_breakdown = []
    for cat, amount in sorted(by_category.items(), key=lambda x: -x[1]):
        pct = (amount / total * 100) if total > 0 else 0
        category_breakdown.append({
            "category": cat,
            "total": round(amount, 2),
            "percent": round(pct, 1),
        })

    risk = "Low"
    if total > RISK_HIGH:
        risk = "High"
    elif total > RISK_MEDIUM:
        risk = "Medium"

    parts = [f"Toplam harcama: {total:,.0f} birim. "]
    if category_breakdown:
        top = category_breakdown[0]
        parts.append(f"En büyük kalem: {top['category']} (%{top['percent']}). ")
    if risk == "High":
        parts.append("Harcamalar yüksek; birkaç kategoride kısıntı yapmanızı öneriyorum.")
    elif risk == "Medium":
        parts.append("Orta seviye. Hedeflerinize göre bazı kategorilerde küçük ayarlar faydalı olabilir.")
    else:
        parts.append("Genel görünüm kontrollü; bütçenize uygun ilerliyorsunuz.")
    feedback = "".join(parts)

    tips = []
    for item in category_breakdown:
        cat = item["category"]
        pct = item["percent"]
        target = CATEGORY_TARGETS.get(cat)
        if target is not None and pct > target + 10:
            tips.append(
                f"{cat} harcaması hedefin üzerinde (%{pct:.0f}). "
                f"Hedef ~%{target}; bu kategoride kısıntı yapmayı deneyin."
            )
    if total > 3000 and not tips:
        tips.append("Toplam harcama yüksek. Eğlence ve dışarıda yemek gibi esnek kalemleri azaltmak en hızlı tasarruf sağlar.")
    if risk == "High":
        tips.insert(0, "Acil: Harcamaları düşürmek için önce en büyük iki kategoriye odaklanın.")
    if not tips:
        tips.append("Mevcut dağılım makul görünüyor. Küçük tasarruflar için gereksiz abonelikleri gözden geçirin.")

    return feedback, risk, category_breakdown, tips


@app.before_request
def _before():
    request._start = time.perf_counter()


@app.after_request
def _after(response):
    if hasattr(request, "_start"):
        elapsed = time.perf_counter() - request._start
        app.logger.info("%s %s %.3fs", request.method, request.path, elapsed)
    return response


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok"})


@app.route("/analyze_spending", methods=["POST"])
def analyze_spending():
    try:
        data = request.get_json() or {}
        user_id = data.get("user_id")
        if user_id is not None and not isinstance(user_id, str):
            user_id = str(user_id)
        else:
            user_id = str(user_id) if user_id else ""

        expenses = _normalize_expenses(data.get("expenses", []))

        feedback, risk_level, category_breakdown, tips = analyze(expenses)
        total_spent = sum(e["amount"] for e in expenses)
        meta = {"total_spent": round(total_spent, 2), "period_days": None}

        return jsonify({
            "feedback": feedback,
            "risk_level": risk_level,
            "category_breakdown": category_breakdown,
            "tips": tips,
            "meta": meta,
        })
    except Exception as e:
        app.logger.exception("analyze_spending error")
        return jsonify({
            "feedback": f"Analiz sırasında hata: {str(e)}",
            "risk_level": "Bilinmiyor",
            "category_breakdown": [],
            "tips": [],
            "meta": {"total_spent": 0, "period_days": None},
        }), 500


@app.route("/", methods=["GET"])
def root():
    return jsonify({"service": "Pusula AI", "status": "ok", "port": PORT})


if __name__ == "__main__":
    print(f"Pusula AI http://localhost:{PORT}")
    app.run(host="0.0.0.0", port=PORT, debug=False)
