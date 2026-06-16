#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

if [[ ! -f .env.prod ]]; then
  echo "Missing ${SCRIPT_DIR}/.env.prod"
  exit 1
fi

echo "Checking ports 80 and 443..."
if ss -ltn '( sport = :80 or sport = :443 )' | grep -q LISTEN; then
  echo "Port 80 or 443 is already in use. Resolve that before deployment."
  ss -ltnp '( sport = :80 or sport = :443 )' || true
  exit 1
fi

echo "Rendering compose config..."
docker compose --env-file .env.prod -f docker-compose.prod.yml config >/tmp/ncihl-compose.rendered.yml

echo "Building images..."
docker compose --env-file .env.prod -f docker-compose.prod.yml build --no-cache

echo "Starting stack..."
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d

echo "Current status:"
docker compose --env-file .env.prod -f docker-compose.prod.yml ps

echo
echo "Deployment complete."
echo "Public: https://ncihl.gov.sd"
echo "Admin:  https://ncihl.gov.sd/admin"
echo "API:    https://ncihl.gov.sd/api"
