package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestDeriveTenantID(t *testing.T) {
	if got := deriveTenantID(""); got != "00000000-0000-0000-0000-000000000000" {
		t.Errorf("deriveTenantID(\"\") = %q", got)
	}
	got := deriveTenantID("admin@pusula.com")
	if len(got) != 36 || !strings.HasPrefix(got, "00000000-0000-0000-0000-") {
		t.Errorf("deriveTenantID(admin@...) = %q", got)
	}
}

func TestHashRefreshToken(t *testing.T) {
	h := hashRefreshToken("abc")
	if len(h) != 64 {
		t.Errorf("expected 64-char hex, got len %d", len(h))
	}
	if h == hashRefreshToken("xyz") {
		t.Error("different tokens should hash to different values")
	}
}

func TestHealthHandler(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/health", nil)
	rr := httptest.NewRecorder()
	healthHandler(rr, req)
	if rr.Code != http.StatusOK {
		t.Errorf("health status = %d", rr.Code)
	}
	if !strings.Contains(rr.Body.String(), "ok") {
		t.Errorf("body = %s", rr.Body.String())
	}
}

func TestRootHandler(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/v1", nil)
	rr := httptest.NewRecorder()
	rootHandler(rr, req)
	if rr.Code != http.StatusOK {
		t.Errorf("root status = %d", rr.Code)
	}
}
