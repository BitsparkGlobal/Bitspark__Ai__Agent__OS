# IAM & GitHub OIDC Setup

**Status:** Implemented in `infrastructure/terraform/modules/oidc/` and `iam/` | **Requires AWS account access**.

## Zero Static AWS Keys
GitHub Actions authenticates to AWS via OIDC (`https://token.actions.githubusercontent.com`, audience `sts.amazonaws.com`).
Trust policies restrict `token.actions.githubusercontent.com:sub` to:
- `repo:<owner>/<repo>:environment:development`
- `repo:<owner>/<repo>:environment:staging`
- `repo:<owner>/<repo>:environment:production`

## Separate Least-Privilege Roles
- `github-deploy-app`: ECR push/pull, ECS register/update/run-task, `iam:PassRole` restricted to ECS roles.
- `github-deploy-infra`: Terraform state S3 access + infrastructure management.
- **ECS Task Roles:** Separate roles for `laravel-api`, `laravel-worker`, `python-ai` (read-only RAG S3 bucket, no DB secrets), `temporal-worker`, and `ecs-task-execution`.
