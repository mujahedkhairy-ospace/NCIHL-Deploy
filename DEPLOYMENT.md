# NCIHL VPS Deployment

This repo is prepared for a Docker-based VPS deployment that does not use host ports `3001`, `3002`, `4000`, or `5000`.

## Deployment shape

- Public site: `https://ncihl.gov.sd`
- Admin site: `https://ncihl.gov.sd/admin`
- Backend API: `https://ncihl.gov.sd/api`
- Reverse proxy / TLS: existing host nginx on port `80`
- MongoDB: internal container only, no host port exposure

## Files already prepared

- Compose stack: `infra/docker-compose.prod.yml`
- Nginx site config: `infra/nginx-ncihl.conf`
- Production env file: `infra/.env.prod`
- VPS bootstrap script: `infra/bootstrap-vps.sh`
- Deploy script: `infra/deploy-prod.sh`
- Health check script: `infra/check-prod.sh`

## DNS

Your current DNS is enough:

- `ncihl.gov.sd -> 82.29.164.252`

No extra subdomains are required.

## Full deployment steps

### 1. Bootstrap the VPS once

SSH into the server:

```bash
ssh root@82.29.164.252
```

Install Docker and prepare the target directory:

```bash
mkdir -p /opt/ncihl
```

Copy this repo to the VPS into `/opt/ncihl`. You can use either `git clone` on the server or copy the local folder with `scp`/`rsync`.

If you copied the repo already, run:

```bash
cd /opt/ncihl/infra
chmod +x bootstrap-vps.sh deploy-prod.sh check-prod.sh
./bootstrap-vps.sh
```

### 2. Edit the production environment

Open:

```bash
nano /opt/ncihl/infra/.env.prod
```

Replace these placeholders:

- `JWT_SECRET`
- `TWILIO_ACCOUNT_SID`
- `TWILIO_AUTH_TOKEN`
- `TWILIO_PHONE_NUMBER`

Do not change:

- `PUBLIC_DOMAIN=ncihl.gov.sd`
- `COOKIE_DOMAIN=.ncihl.gov.sd`

### 3. Make sure localhost app ports are free

Run:

```bash
ss -ltnp '( sport = :3100 or sport = :3101 or sport = :5100 )'
```

If nothing important is listening there, continue.

### 4. Deploy

Run:

```bash
cd /opt/ncihl/infra
./deploy-prod.sh
```

That script will:

- check ports `3100`, `3101`, and `5100`
- validate the compose file
- build all images
- start the stack
- install the nginx site config
- reload nginx

### 5. Verify

Run:

```bash
cd /opt/ncihl/infra
./check-prod.sh
```

Then open:

- `https://ncihl.gov.sd`
- `https://ncihl.gov.sd/admin`
- `https://ncihl.gov.sd/api`

## Seed admin users on the VPS

If you want the demo accounts on the server:

```bash
cd /opt/ncihl/infra
docker compose --env-file .env.prod -f docker-compose.prod.yml exec backend npm run seed:demo-users
```

## Update after code changes

```bash
cd /opt/ncihl
git pull
cd infra
./deploy-prod.sh
```

## Rollback / restart helpers

Restart the stack:

```bash
cd /opt/ncihl/infra
docker compose --env-file .env.prod -f docker-compose.prod.yml restart
```

Stop the stack:

```bash
cd /opt/ncihl/infra
docker compose --env-file .env.prod -f docker-compose.prod.yml down
```

## Notes

- This setup intentionally avoids publishing backend/admin/public app ports on the host.
- Host nginx remains the only public listener.
- The apps bind only to `127.0.0.1:3100`, `127.0.0.1:3101`, and `127.0.0.1:5100`.
- The backend cookie domain is configurable through `COOKIE_DOMAIN`.
- The admin app is deployed under `/admin`.
