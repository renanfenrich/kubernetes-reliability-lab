#!/usr/bin/env bash
set -euo pipefail

expected="kind-reliability-lab"
actual="$(kubectl config current-context 2>/dev/null || true)"

if [[ "$actual" != "$expected" ]]; then
  echo "refusing cluster operation: expected context '$expected', got '${actual:-none}'" >&2
  exit 1
fi
