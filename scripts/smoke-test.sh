#!/usr/bin/env bash
set -euo pipefail

"$(dirname "$0")/ensure-local-context.sh"
kubectl -n reliability-lab rollout status deployment/reliability-api --timeout=2m

kubectl -n reliability-lab port-forward service/reliability-api 18080:80 >/tmp/reliability-lab-port-forward.log 2>&1 &
port_forward_pid=$!
trap 'kill "$port_forward_pid" 2>/dev/null || true' EXIT

for _ in {1..20}; do
  if curl --fail --silent http://127.0.0.1:18080/health/ready >/dev/null; then
    curl --fail --silent http://127.0.0.1:18080/
    curl --fail --silent http://127.0.0.1:18080/metrics | grep -q reliability_api_http_requests_total
    echo "smoke test passed"
    exit 0
  fi
  sleep 1
done

echo "smoke test failed; port-forward log:" >&2
sed -n '1,80p' /tmp/reliability-lab-port-forward.log >&2
exit 1
