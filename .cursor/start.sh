#!/usr/bin/env bash
# Per-boot startup: serve the static site with Python's built-in HTTP server.
# Idempotent — exits early if the server is already responding on the port.
set -euo pipefail

PORT="${PORT:-8000}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="/tmp/static-server.log"

if curl -sf "http://localhost:${PORT}/" >/dev/null 2>&1; then
  echo "Static server already running on port ${PORT}"
  exit 0
fi

cd "${REPO_ROOT}"
nohup python3 -m http.server "${PORT}" >"${LOG_FILE}" 2>&1 &

for _ in $(seq 1 30); do
  if curl -sf "http://localhost:${PORT}/" >/dev/null 2>&1; then
    echo "Static server ready on port ${PORT} (serving ${REPO_ROOT})"
    exit 0
  fi
  sleep 1
done

echo "Static server failed to become ready on port ${PORT}" >&2
cat "${LOG_FILE}" >&2 || true
exit 1
