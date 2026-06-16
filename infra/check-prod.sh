#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

docker compose --env-file .env.prod -f docker-compose.prod.yml ps
echo
docker compose --env-file .env.prod -f docker-compose.prod.yml logs --tail=80 backend
echo
docker compose --env-file .env.prod -f docker-compose.prod.yml logs --tail=80 public
echo
docker compose --env-file .env.prod -f docker-compose.prod.yml logs --tail=80 admin
echo
curl -I -s https://ncihl.gov.sd || true
echo
curl -I -s https://ncihl.gov.sd/admin || true
echo
curl -I -s https://ncihl.gov.sd/api || true
