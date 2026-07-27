#!/usr/bin/env bash
set -euo pipefail

minimum_instances=512
current_instances="$(sysctl -n fs.inotify.max_user_instances 2>/dev/null || echo 0)"

if (( current_instances < minimum_instances )); then
  cat >&2 <<EOF
observability requires fs.inotify.max_user_instances >= $minimum_instances
current value: $current_instances

Apply a reviewed host setting before retrying:
  sudo sysctl -w fs.inotify.max_user_instances=$minimum_instances

This repository does not change host kernel settings automatically.
EOF
  exit 1
fi
