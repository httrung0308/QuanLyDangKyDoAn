# Environment (Docker Postgres + pgAdmin)

Local infra for the Spring Boot backend.

## Quick start

```bash
cd backend/environment
cp .env.example .env
docker compose up -d            # postgres only
docker compose --profile tools up -d   # postgres + pgadmin (port 5050)
```

Postgres listens on `localhost:5432` (override via `POSTGRES_PORT`).
Schema is managed by Flyway from `backend/src/main/resources/db/migration/`.

## Reset

```bash
docker compose down -v
rm -rf postgres/data
docker compose up -d
```

## Notes

- `postgres/data/` is gitignored (volume).
- `init.sql` runs only on first boot (empty data dir) — enables `pgcrypto`.
- Never commit `.env` or `firebase-service-account.json`.
