#!/usr/bin/env bash
set -euo pipefail
: "${PORT:?}"
: "${API_PORT:?}"

html="$(curl -fsS "http://127.0.0.1:${PORT}/")"
grep -q 'Edge Backup Railway' <<<"$html"

health="$(curl -fsS "http://127.0.0.1:${API_PORT}/health")"
grep -qE '"status"[[:space:]]*:[[:space:]]*"ok"' <<<"$health"

status="$(curl -fsS "http://127.0.0.1:${API_PORT}/api/v1/status")"
grep -q '"catcher"' <<<"$status"

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PY="${REPO_ROOT}/backend/.venv/bin/python"
[[ -x "$PY" ]] || PY=python3
"$PY" -m pip install -q pytest httpx requests rich
"$PY" -m pytest "$REPO_ROOT/tests/unit" "$REPO_ROOT/tests/integration" -q --tb=line