## How to use this project
1. setup environment variables in.env file
2. run `docker-compose up -d`

---

## Standalone Kong API Gateway (DB mode) for another repository

This repo now includes a reusable Kong stack that you can copy/use in your target service repository.

### Files
- `docker-compose.kong.yml` : Kong + PostgreSQL + migrations
- `.env.kong.example` : Kong environment template
- `scripts/kong-bootstrap.sh` : Admin API bootstrap for routes

### 1) Prepare env
```bash
cp .env.kong.example .env.kong
```

Adjust values if needed (especially `UPSTREAM_HOST` / `UPSTREAM_PORT`).

> If your app runs on host machine at port 3030, keep:
> `UPSTREAM_HOST=host.docker.internal` and `UPSTREAM_PORT=3030`

### 2) Start Kong stack
```bash
docker compose --env-file .env.kong -f docker-compose.kong.yml up -d kong-db
docker compose --env-file .env.kong -f docker-compose.kong.yml up kong-migrations
docker compose --env-file .env.kong -f docker-compose.kong.yml up -d kong
```

### 3) Provision service/routes
```bash
chmod +x scripts/kong-bootstrap.sh
set -a && source .env.kong && set +a
./scripts/kong-bootstrap.sh
```

This creates one upstream service and 3 routes:
- `/auth` -> `http://<upstream>:3030/auth`
- `/chats` -> `http://<upstream>:3030/chats`
- `/users` -> `http://<upstream>:3030/users`

### 4) Verify
```bash
curl -i http://localhost:8000/auth
curl -i http://localhost:8000/chats
curl -i http://localhost:8000/users
curl -s http://localhost:8001/services | jq .
curl -s http://localhost:8001/routes | jq .
```

### Autoscaling notes
- **Docker Compose**: no true automatic autoscaling (manual replica scaling only).
- For true autoscale per service, use **Kubernetes HPA** (recommended for production).
