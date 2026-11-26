# ABOS Cloud Architecture

**Status:** Implemented in Terraform & GitHub Actions | **Not yet deployed** (requires AWS account bootstrap).

## Overview
- **Frontend:** Next.js on AWS Amplify Hosting (`amplify.yml`), `NEXT_PUBLIC_*` variables only.
- **Main Business Backend:** Laravel 12 API + Laravel Queue/Horizon Workers on Amazon ECS Fargate (`laravel-api`, `laravel-worker`).
- **AI Service:** Python FastAPI (`services/python-ai/`) on private ECS Fargate (`python-ai.<env>.abos.local:8000`), reachable only from Laravel API, Laravel Workers, and Temporal Workers.
- **Workflow Orchestration:** Temporal Cloud (preferred initial) + ECS Fargate Temporal Workers (`temporal-worker`).
- **Data Layer:** Amazon RDS PostgreSQL 16 (Multi-AZ in production, `rds.force_ssl=1`, isolated DB subnets), Amazon ElastiCache Redis 7.1 (TLS + at-rest KMS encryption), Amazon S3 (KMS-encrypted, public access blocked).
- **Edge & Security:** ALB + AWS WAFv2 + ACM TLS + KMS + Secrets Manager + GitHub OIDC.
