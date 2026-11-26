# Production Deployment Runbook

**Status:** Ready for AWS bootstrap | **Not yet deployed**.

## Initial Bootstrap Checklist (Requires AWS Account Access)
1. Initialize Git repository (`git init`) and push to GitHub with `develop`, `staging`, and `main` branches.
2. Run `infrastructure/terraform/bootstrap/` once in AWS to create the encrypted S3 Terraform state bucket.
3. Update `infrastructure/terraform/environments/{dev,staging,production}/terraform.tfvars` with your `github_repository`, `tfstate_bucket_name`, and optional Route 53 domain.
4. Run `terraform apply` for `dev` (and `staging`/`production`), then copy output `github_deploy_app_role_arn` and `github_deploy_infra_role_arn` into GitHub Environment Secrets (`AWS_DEPLOY_ROLE_ARN`, `AWS_INFRA_ROLE_ARN`).
5. Populate initial secret values in AWS Secrets Manager (`abos/<env>/laravel-app` with `APP_KEY`, `abos/<env>/temporal-cloud`, `abos/<env>/python-ai`).
6. Push to `develop` -> verify automated CI, ECR push, migration task, ECS deploy, and `/api/health/ready`.
