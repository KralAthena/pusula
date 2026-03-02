"""Pytest for Pusula AI server."""
import os
import pytest

os.environ.setdefault("RISK_THRESHOLDS", "2500,5000")

from server import analyze, _normalize_expenses, app


def test_normalize_expenses_empty():
    assert _normalize_expenses([]) == []
    assert _normalize_expenses(None) == []


def test_normalize_expenses_valid():
    out = _normalize_expenses([{"amount": 100, "category": "Food"}])
    assert len(out) == 1
    assert out[0]["amount"] == 100.0
    assert out[0]["category"] == "Food"


def test_normalize_expenses_invalid_items():
    out = _normalize_expenses([{"amount": "x"}, {}, {"amount": 50, "category": "Rent"}])
    assert len(out) == 3
    assert out[2]["category"] == "Rent"
    assert out[2]["amount"] == 50.0


def test_analyze_empty():
    feedback, risk, breakdown, tips = analyze([])
    assert risk == "Low"
    assert feedback
    assert isinstance(breakdown, list)
    assert len(tips) >= 1


def test_analyze_with_expenses():
    expenses = [{"amount": 100, "category": "Food"}, {"amount": 200, "category": "Transport"}]
    feedback, risk, breakdown, tips = analyze(expenses)
    assert risk == "Low"
    assert len(breakdown) == 2
    assert breakdown[0]["category"] == "Transport"
    assert breakdown[0]["total"] == 200
    assert breakdown[1]["category"] == "Food"
    assert breakdown[1]["percent"] == 33.3


def test_analyze_high_risk():
    expenses = [{"amount": 6000, "category": "General"}]
    feedback, risk, breakdown, tips = analyze(expenses)
    assert risk == "High"


@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as c:
        yield c


def test_health(client):
    r = client.get("/health")
    assert r.status_code == 200
    assert r.get_json()["status"] == "ok"


def test_analyze_spending_empty(client):
    r = client.post("/analyze_spending", json={"user_id": "u1", "expenses": []})
    assert r.status_code == 200
    data = r.get_json()
    assert data["risk_level"] == "Low"
    assert "feedback" in data
    assert "category_breakdown" in data
    assert "tips" in data
    assert data.get("meta", {}).get("total_spent") == 0


def test_analyze_spending_with_data(client):
    r = client.post(
        "/analyze_spending",
        json={"user_id": "u1", "expenses": [{"amount": 100, "category": "Food"}]},
    )
    assert r.status_code == 200
    data = r.get_json()
    assert data["risk_level"] == "Low"
    assert data["meta"]["total_spent"] == 100
