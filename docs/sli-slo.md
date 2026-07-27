# SLI, SLO, and error budget

## Availability SLI

The good-event ratio over a window is:

```promql
1 - (
  sum(rate(reliability_api_http_requests_total{code=~"5.."}[30d]))
  /
  sum(rate(reliability_api_http_requests_total[30d]))
)
```

Requests to health and metrics endpoints are included in this initial example.
A production design would classify routes and synthetic traffic explicitly.

## Latency SLI

The p95 request latency over five minutes is:

```promql
histogram_quantile(
  0.95,
  sum by (le) (rate(reliability_api_http_request_duration_seconds_bucket[5m]))
)
```

## Availability SLO

Target: **99.9% successful requests over a rolling 30-day window**.

The 0.1% error budget permits approximately 43 minutes 12 seconds of equivalent
total unavailability in 30 days. Error budget is a policy tool: when exhausted,
pause reliability-risking changes and prioritize restoration and prevention.

## Burn-rate alert

`observability/manifests/burn-rate-rule.yaml` pages when both the 5-minute and
1-hour error ratios burn the 0.1% budget faster than 14.4x for two minutes.
The paired windows suppress short noise while identifying rapid budget loss.
The local Alertmanager receiver is intentionally non-delivering and secret-free.
