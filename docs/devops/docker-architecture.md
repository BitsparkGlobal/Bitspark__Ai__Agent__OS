# Docker Container Architecture

**Status:** Implemented in `docker/` | **Not built locally** (`docker` CLI not installed on this workstation; built & scanned in GitHub Actions).

## Services & Images
- `docker/laravel-api/Dockerfile`: Multi-stage (`composer:2.8.4` + `node:22.14.0-alpine` + `php:8.2.27-fpm-alpine` with Nginx on port `8080`), non-root `www-data`, OPcache enabled, `HEALTHCHECK` on `/api/health/live`.
- `docker/laravel-worker/Dockerfile`: Multi-stage (`composer:2.8.4` + `php:8.2.27-cli-alpine`), non-root `www-data`, runs `php artisan queue:work redis` with `STOPSIGNAL SIGTERM`.
- `docker/python-ai/Dockerfile`: Multi-stage (`python:3.12.8-slim`), non-root `appuser`, Uvicorn on port `8000` with graceful shutdown, `HEALTHCHECK` on `/internal/health/live`.
- `docker/temporal-worker/Dockerfile`: Multi-stage (`python:3.12.8-slim`), non-root `appuser`, heartbeat `HEALTHCHECK` on `/tmp/worker_heartbeat`.
