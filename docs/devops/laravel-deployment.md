# Laravel API & Worker Deployment

**Status:** Implemented (`HealthController.php`, `routes/api.php`, `docker/laravel-api/`, `docker/laravel-worker/`, `laravel-deploy.yml`, `laravel-worker-deploy.yml`).

## Health Endpoints
- `GET /api/health/live` -> `200 {"status":"ok","service":"laravel-api"}`
- `GET /api/health/ready` -> Checks PostgreSQL (`SELECT 1`) and Cache/Redis; returns `200` when ready or `503` when degraded without leaking credentials or stack traces.

## Runtime Configuration
- Production containers cache config/routes/views at startup (`entrypoint.sh`) using Secrets Manager-injected `APP_KEY`, `DB_USERNAME`, and `DB_PASSWORD`.
- Workers process priority queues (`critical,integrations,notifications,ai,analytics,default`) with `SIGTERM` graceful shutdown.
