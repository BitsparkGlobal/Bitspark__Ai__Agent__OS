# Cost Management

**Status:** Implemented in `infrastructure/terraform/environments/` and `modules/monitoring/` | **Not yet deployed**.

## Cost Controls
- **Environment Right-Sizing:** `dev` uses 1 NAT Gateway, no interface VPC endpoints, `db.t4g.micro`, `cache.t4g.micro`, and 14-day log retention.
- **ECS Autoscaling:** `laravel-api` scales between `desired_count` and `max_count` based on 65% CPU target tracking.
- **Storage & Registry Lifecycle:** ECR expires untagged images after 7 days and keeps max 25 tagged images; S3 transitions noncurrent versions to `STANDARD_IA` at 30 days and expires at 90 days.
- **AWS Budgets:** Monthly cost alert at 80% of budget (`$150` dev, `$400` staging, `$2,000` prod) sent to SNS.
- **Resource Tagging:** `Project`, `Environment`, `ManagedBy`, and `CostCenter` applied via Terraform `default_tags`.
