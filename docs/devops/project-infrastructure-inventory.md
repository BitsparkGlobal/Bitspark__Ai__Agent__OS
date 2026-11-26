# Project Infrastructure Inventory

**Audit Date:** 2026-11-26 (Updated after monorepo restructuring)  
**Repository:** `Bitspark__Ai__Agent__OS`

---

## 1. Existing Application Services (Monorepo Layout)

| Service | Status in Repository | Location | Stack & Notes |
| --- | --- | --- | --- |
| **Laravel Business Backend** | **Present** | `backend/` | Laravel 12 (`laravel/framework` v12.74.0), PHP 8.2, `/api/health/live` & `/api/health/ready` |
| **Next.js Frontend** | **Present** | `frontend/` | Next.js, React, TypeScript, Tailwind CSS, TanStack Query, Zustand |
| **Python FastAPI AI Service** | **Present** | `ai/` | Python FastAPI + Pydantic, `/internal/health/live` & `/internal/health/ready` |
| **Temporal Workers** | **Present** | `temporal/` | Python Temporal worker entrypoint + heartbeat health check |
| **Dockerfiles** | **Present** | `docker/` | `laravel-api`, `laravel-worker`, `python-ai`, `temporal-worker` |
| **Terraform IaC** | **Present** | `infrastructure/terraform/` | `bootstrap/`, `modules/`, `environments/{dev,staging,production}/`, `policies/` |
| **GitHub Actions CI/CD** | **Present** | `.github/workflows/` | Separate CI & CD pipelines per service + Terraform plan/apply |

---

## 2. Application Entry Points

- **Frontend (`frontend/`):** `frontend/src/app/layout.tsx`, `frontend/src/app/page.tsx`
- **Laravel HTTP / Web (`backend/`):** `backend/public/index.php`, `backend/bootstrap/app.php`, `backend/routes/api.php`, `backend/routes/web.php`
- **Laravel CLI / Artisan (`backend/`):** `backend/artisan`, `backend/routes/console.php`
- **Python AI (`ai/`):** `ai/app/main.py`
- **Temporal Worker (`temporal/`):** `temporal/worker.py`

---

## 3. Build & Test Commands

- **Backend (`backend/`):** `composer install --no-interaction --prefer-dist`, `php artisan test`, `./vendor/bin/pint --test`
- **Frontend (`frontend/`):** `npm ci`, `npm run lint`, `npm run build`
- **Python AI (`ai/`):** `pip install -r requirements.txt`, `PYTHONPATH=. pytest -v`, `ruff check .`
- **Temporal Worker (`temporal/`):** `pip install -r requirements.txt`, `PYTHONPATH=. pytest -v`, `ruff check .`
- **Infrastructure (`infrastructure/terraform/`):** `terraform fmt -check -recursive`, `terraform init -backend=false && terraform validate` (executed in GitHub Actions)

---

## 4. Runtime Versions (Observed Locally)

| Tool / Runtime | Local Version | Notes |
| --- | --- | --- |
| **PHP** | `8.2.12` | `backend/composer.json` requires `^8.2` |
| **Composer** | `2.10.3` | Installed globally |
| **Node.js** | `v22.14.0` | Installed globally |
| **npm** | `10.9.2` | Installed globally |
| **Python** | `3.15.0` | Installed globally |
| **Terraform / Docker / AWS CLI** | **Not installed locally** | Validated & executed via GitHub Actions |
