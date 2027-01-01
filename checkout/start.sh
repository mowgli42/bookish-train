#!/usr/bin/env bash
# Start Catcher API + Svelte dashboard on checkout-assigned ports.
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?}"
: "${PORT:?}"
: "${API_PORT:?}"
: "${LOOP_ROOT:?}"

# shellcheck source=/dev/null
source "${LOOP_ROOT}/scripts/checkout/_lib.sh"

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIDFILE="$CHECKOUT_ARTIFACTS/pids.txt"
: >"$PIDFILE"

record_pid() { echo "$1" >>"$PIDFILE"; }

VENV="$REPO_ROOT/backend/.venv"
if [[ ! -x "$VENV/bin/pip" ]]; then
  python3 -m venv "$VENV"
fi
"$VENV/bin/pip" install -q -r "$REPO_ROOT/backend/requirements.txt"

export DEMO_MODE=1
PORT="$API_PORT" bash "$REPO_ROOT/scripts/run-backend.sh" &
record_pid $!

if [[ ! -d "$REPO_ROOT/frontend/node_modules" ]]; then
  npm --prefix "$REPO_ROOT/frontend" ci --silent
fi

VITE_PROXY_API="http://127.0.0.1:${API_PORT}" \
  npm --prefix "$REPO_ROOT/frontend" run dev -- --host 127.0.0.1 --port "$PORT" &
record_pid $!

wait_for_port "$API_PORT" 30
wait_for_port "$PORT" 30