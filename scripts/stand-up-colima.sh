#!/usr/bin/env bash
# Local pipeline stand via Colima (macOS). Starts VM if needed, then docker compose.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

COLIMA_CPU="${COLIMA_CPU:-4}"
COLIMA_MEMORY="${COLIMA_MEMORY:-6}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8800/api/health}"
GATEWAY_URL="${GATEWAY_URL:-http://127.0.0.1:9821/}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-30}"
RETRY_DELAY="${RETRY_DELAY:-2}"

if ! command -v colima >/dev/null 2>&1; then
  echo "colima not found. Install: brew install colima docker" >&2
  exit 1
fi

if ! colima status >/dev/null 2>&1; then
  echo "Starting Colima (cpu=${COLIMA_CPU}, memory=${COLIMA_MEMORY}GiB)..."
  colima start --cpu "$COLIMA_CPU" --memory "$COLIMA_MEMORY"
else
  echo "Colima already running."
fi

docker context use colima >/dev/null

echo "Building and starting compose stack..."
docker compose up -d --build

echo "Waiting for backend health: ${HEALTH_URL}"
for attempt in $(seq 1 "$MAX_ATTEMPTS"); do
  if curl -sf "$HEALTH_URL" >/dev/null; then
    echo "Health OK (${HEALTH_URL})"
    if curl -sf -o /dev/null "$GATEWAY_URL"; then
      echo "Gateway OK (${GATEWAY_URL})"
    else
      echo "Warning: gateway not ready yet (${GATEWAY_URL})" >&2
    fi
    echo "UI (same-origin SPA + /api): http://localhost:9821/  (not :9811)"
    exit 0
  fi
  sleep "$RETRY_DELAY"
done

echo "Health check failed after ${MAX_ATTEMPTS} attempts: ${HEALTH_URL}" >&2
docker compose ps >&2 || true
exit 1
