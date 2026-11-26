# AWS Networking Architecture

**Status:** Implemented in `infrastructure/terraform/modules/networking/` and `security/` | **Not yet deployed**.

## Subnets & Routing
- **Public Subnets (2+ AZs):** ALB and NAT Gateways (`nat_gateway_count = 1` in dev/staging, `2` in production).
- **Private App Subnets (2+ AZs):** ECS Fargate services (`laravel-api`, `laravel-worker`, `python-ai`, `temporal-worker`) and ElastiCache Redis.
- **Isolated DB Subnets (2+ AZs):** RDS PostgreSQL only (no route to IGW or NAT).

## Least-Privilege Security Groups
- `alb_sg` (80/443 from internet) -> `laravel_api_sg` (8080 from `alb_sg` and `temporal_worker_sg`).
- `python_ai_sg` (8000 ONLY from `laravel_api_sg`, `laravel_worker_sg`, `temporal_worker_sg`).
- `rds_sg` (5432 ONLY from `laravel_api_sg`, `laravel_worker_sg` — **no Python AI direct DB access**).
- `redis_sg` (6379 ONLY from `laravel_api_sg`, `laravel_worker_sg`).
- **VPC Flow Logs:** Enabled (`ALL` traffic) to KMS-encrypted CloudWatch Log Group.
- **VPC Endpoints:** S3 Gateway endpoint in all environments; ECR/Logs/Secrets Manager interface endpoints enabled in `staging` and `production`.
