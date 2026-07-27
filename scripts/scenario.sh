#!/usr/bin/env bash
set -euo pipefail

action="${1:-}"
scenario="${2:-}"
case "$scenario" in
  crashloop-invalid-config|oomkilled-memory-limit) ;;
  *)
    echo "scenario must be crashloop-invalid-config or oomkilled-memory-limit" >&2
    exit 2
    ;;
esac

"$(dirname "$0")/ensure-local-context.sh"

release="reliability-lab"
namespace="reliability-lab"
chart="./charts/reliability-lab"
base="$chart/values.yaml"
scenario_values="./scenarios/$scenario/values.yaml"

case "$action" in
  run)
    helm upgrade --install "$release" "$chart" \
      --namespace "$namespace" \
      --create-namespace \
      --values "$base" \
      --values "$scenario_values"
    echo "scenario applied: $scenario"
    echo "inspect with: kubectl -n $namespace get pods --watch"
    ;;
  cleanup)
    helm upgrade --install "$release" "$chart" \
      --namespace "$namespace" \
      --create-namespace \
      --values "$base" \
      --wait \
      --timeout 2m
    echo "scenario cleaned up; base workload is ready"
    ;;
  *)
    echo "action must be run or cleanup" >&2
    exit 2
    ;;
esac
