#!/usr/bin/env sh
set -eu

ADMIN_URL="${KONG_ADMIN_URL:-http://localhost:8001}"
UPSTREAM_HOST="${UPSTREAM_HOST:-host.docker.internal}"
UPSTREAM_PORT="${UPSTREAM_PORT:-3030}"
SERVICE_NAME="${KONG_SERVICE_NAME:-chat-app}"

echo "[1/4] Creating/updating service: ${SERVICE_NAME}"
curl -sS -X PUT "${ADMIN_URL}/services/${SERVICE_NAME}" \
  --data "url=http://${UPSTREAM_HOST}:${UPSTREAM_PORT}" >/dev/null

echo "[2/4] Creating/updating route: auth"
curl -sS -X PUT "${ADMIN_URL}/routes/auth-route" \
  --data "service.name=${SERVICE_NAME}" \
  --data "paths[]=/auth" \
  --data "strip_path=false" >/dev/null

echo "[3/4] Creating/updating route: chats"
curl -sS -X PUT "${ADMIN_URL}/routes/chats-route" \
  --data "service.name=${SERVICE_NAME}" \
  --data "paths[]=/chats" \
  --data "strip_path=false" >/dev/null

echo "[4/4] Creating/updating route: users"
curl -sS -X PUT "${ADMIN_URL}/routes/users-route" \
  --data "service.name=${SERVICE_NAME}" \
  --data "paths[]=/users" \
  --data "strip_path=false" >/dev/null

echo "Kong bootstrap complete."
echo "Proxy endpoints now available via http://localhost:8000/auth, /chats, /users"
