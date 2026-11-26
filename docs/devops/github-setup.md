# GitHub Repository & Branching Setup

**Status:** Workflows implemented in `.github/workflows/` | **Requires GitHub repository initialization & settings**.

## Branching Model
- `feature/*` -> Pull Request to `develop` (runs CI checks + Terraform plan).
- `develop` -> Auto-deploys to `development` environment.
- `staging` -> Auto-deploys to `staging` environment.
- `main` -> Protected `production` deployment (requires PR approval, passing CI status checks, and GitHub `production` environment manual approval).

## Required GitHub Environments & Secrets
Create GitHub Environments: `development`, `staging`, `production` (add required reviewers on `production`).
Per-environment Secrets:
- `AWS_DEPLOY_ROLE_ARN` (output from Terraform `github_deploy_app_role_arn`)
- `AWS_INFRA_ROLE_ARN` (output from Terraform `github_deploy_infra_role_arn`)
Per-environment Variables:
- `AWS_REGION` (e.g. `us-east-1`), `TFSTATE_BUCKET`, `API_BASE_URL`, `AMPLIFY_APP_ID`.
