package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"
)

type metrics struct {
	mu              sync.Mutex
	requests        map[string]uint64
	durationBuckets []uint64
	durationCount   uint64
	durationSeconds float64
}

var latencyBuckets = []float64{0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1}

func newMetrics() *metrics {
	return &metrics{
		requests:        make(map[string]uint64),
		durationBuckets: make([]uint64, len(latencyBuckets)),
	}
}

func (m *metrics) observe(code int, duration time.Duration) {
	key := strconv.Itoa(code)
	m.mu.Lock()
	defer m.mu.Unlock()
	m.requests[key]++
	seconds := duration.Seconds()
	m.durationCount++
	m.durationSeconds += seconds
	for index, bucket := range latencyBuckets {
		if seconds <= bucket {
			m.durationBuckets[index]++
		}
	}
}

func (m *metrics) handler(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == "/metrics" {
			next.ServeHTTP(w, r)
			return
		}
		start := time.Now()
		recorder := &statusRecorder{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(recorder, r)
		m.observe(recorder.status, time.Since(start))
	})
}

func (m *metrics) render(w http.ResponseWriter) {
	m.mu.Lock()
	defer m.mu.Unlock()
	w.Header().Set("Content-Type", "text/plain; version=0.0.4")
	fmt.Fprintln(w, "# HELP reliability_api_http_requests_total Total HTTP requests.")
	fmt.Fprintln(w, "# TYPE reliability_api_http_requests_total counter")
	for code, count := range m.requests {
		fmt.Fprintf(w, "reliability_api_http_requests_total{code=%q} %d\n", code, count)
	}
	fmt.Fprintln(w, "# HELP reliability_api_http_request_duration_seconds Request latency.")
	fmt.Fprintln(w, "# TYPE reliability_api_http_request_duration_seconds histogram")
	for index, bucket := range latencyBuckets {
		fmt.Fprintf(w, "reliability_api_http_request_duration_seconds_bucket{le=%q} %d\n", strconv.FormatFloat(bucket, 'f', -1, 64), m.durationBuckets[index])
	}
	fmt.Fprintf(w, "reliability_api_http_request_duration_seconds_bucket{le=\"+Inf\"} %d\n", m.durationCount)
	fmt.Fprintf(w, "reliability_api_http_request_duration_seconds_sum %.6f\n", m.durationSeconds)
	fmt.Fprintf(w, "reliability_api_http_request_duration_seconds_count %d\n", m.durationCount)
}

type statusRecorder struct {
	http.ResponseWriter
	status int
}

func (r *statusRecorder) WriteHeader(code int) {
	r.status = code
	r.ResponseWriter.WriteHeader(code)
}

var retainedMemory []byte

func allocateMemoryFromEnvironment() error {
	value := strings.TrimSpace(os.Getenv("MEMORY_ALLOCATION_MB"))
	if value == "" || value == "0" {
		return nil
	}
	megabytes, err := strconv.Atoi(value)
	if err != nil || megabytes < 0 {
		return fmt.Errorf("MEMORY_ALLOCATION_MB must be a non-negative integer")
	}
	retainedMemory = make([]byte, megabytes*1024*1024)
	for index := 0; index < len(retainedMemory); index += 4096 {
		retainedMemory[index] = 1
	}
	return nil
}

func routes(message string, ready *atomic.Bool, applicationMetrics *metrics) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		fmt.Fprintf(w, "{\"message\":%q}\n", message)
	})
	mux.HandleFunc("/health/live", func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	})
	mux.HandleFunc("/health/ready", func(w http.ResponseWriter, _ *http.Request) {
		if !ready.Load() {
			http.Error(w, "not ready", http.StatusServiceUnavailable)
			return
		}
		w.WriteHeader(http.StatusNoContent)
	})
	mux.HandleFunc("/metrics", func(w http.ResponseWriter, _ *http.Request) {
		applicationMetrics.render(w)
	})
	return applicationMetrics.handler(mux)
}

func main() {
	message := strings.TrimSpace(os.Getenv("APP_MESSAGE"))
	if message == "" {
		log.Fatal("APP_MESSAGE must not be empty")
	}
	if err := allocateMemoryFromEnvironment(); err != nil {
		log.Fatal(err)
	}

	var ready atomic.Bool
	ready.Store(true)
	server := &http.Server{
		Addr:              ":8080",
		Handler:           routes(message, &ready, newMetrics()),
		ReadHeaderTimeout: 5 * time.Second,
	}
	log.Printf("reliability-api listening on %s", server.Addr)
	log.Fatal(server.ListenAndServe())
}
