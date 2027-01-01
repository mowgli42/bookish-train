#!/usr/bin/env bash
set -euo pipefail
pids="${CHECKOUT_ARTIFACTS:-}/pids.txt"
[[ -f "$pids" ]] || exit 0
while read -r pid; do
  [[ -n "$pid" ]] || continue
  kill "$pid" 2>/dev/null || true
  pkill -P "$pid" 2>/dev/null || true
done <"$pids"