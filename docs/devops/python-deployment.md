# Python FastAPI AI Service Deployment

**Status:** Implemented (`services/python-ai/`, `docker/python-ai/`, `ci-python.yml`, `python-deploy.yml`).

## Isolation & Security
- Deployed in private app subnets only; **never** exposed to the public ALB.
- Discoverable internally via Cloud Map DNS: `http://python-ai.<env>.abos.local:8000`.
- Security group allows inbound port `8000` only from `laravel-api`, `laravel-worker`, and `temporal-worker`.
- IAM Task Role has read-only access to the RAG S3 bucket and zero access to RDS or DB credentials.

## Health & Tracing
- `GET /internal/health/live` & `GET /internal/health/ready`
- Propagates `X-Correlation-ID` across requests.
