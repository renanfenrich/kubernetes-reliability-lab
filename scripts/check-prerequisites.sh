#!/usr/bin/env bash
set -euo pipefail

missing=0
for command in docker kind kubectl helm kubeconform curl; do
  if ! command -v "$command" >/dev/null; then
    echo "missing required command: $command" >&2
    missing=1
  fi
done

if ! docker info >/dev/null 2>&1; then
  echo "Docker daemon is not available" >&2
  missing=1
fi

exit "$missing"
