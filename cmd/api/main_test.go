package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"
)

func TestHealthAndMetrics(t *testing.T) {
	var ready atomic.Bool
	ready.Store(true)
	handler := routes("hello", &ready, newMetrics())

	for _, path := range []string{"/", "/health/live", "/health/ready"} {
		request := httptest.NewRequest(http.MethodGet, path, nil)
		response := httptest.NewRecorder()
		handler.ServeHTTP(response, request)
		if response.Code >= http.StatusBadRequest {
			t.Fatalf("%s returned %d", path, response.Code)
		}
	}

	request := httptest.NewRequest(http.MethodGet, "/metrics", nil)
	response := httptest.NewRecorder()
	handler.ServeHTTP(response, request)
	body := response.Body.String()
	for _, expected := range []string{
		`reliability_api_http_requests_total{code="200"} 1`,
		`reliability_api_http_requests_total{code="204"} 2`,
		`reliability_api_http_request_duration_seconds_count 3`,
	} {
		if strings.Contains(body, expected) {
			continue
		}
		t.Fatalf("unexpected metrics: %s", response.Body.String())
	}
}
