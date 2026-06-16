#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

if [[ ! -f .env.prod ]]; then
  echo "Missing ${SCRIPT_DIR}/.env.prod"
  exit 1
fi

echo "Checking localhost app ports 3100, 3101, 5100..."
if ss -ltn '( sport = :3100 or sport = :3101 or sport = :5100 )' | grep -q LISTEN; then
  echo "Port 3100, 3101, or 5100 is already in use. Resolve that before deployment."
  ss -ltnp '( sport = :3100 or sport = :3101 or sport = :5100 )' || true
  exit 1
fi

echo "Rendering compose config..."
docker compose --env-file .env.prod -f docker-compose.prod.yml config >/tmp/ncihl-compose.rendered.yml

echo "Building images..."
docker compose --env-file .env.prod -f docker-compose.prod.yml build --no-cache

echo "Starting stack..."
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d

echo "Installing nginx site config..."
cp "${SCRIPT_DIR}/nginx-ncihl.conf" /etc/nginx/sites-available/ncihl.gov.sd
ln -sfn /etc/nginx/sites-available/ncihl.gov.sd /etc/nginx/sites-enabled/ncihl.gov.sd
nginx -t
systemctl reload nginx

echo "Current status:"
docker compose --env-file .env.prod -f docker-compose.prod.yml ps

echo
echo "Deployment complete."
echo "Public: https://ncihl.gov.sd"
echo "Admin:  https://ncihl.gov.sd/admin"
echo "API:    https://ncihl.gov.sd/api"
