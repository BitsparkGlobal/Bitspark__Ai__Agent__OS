# AWS Account Setup

**Status:** Configuration documented | **Requires AWS account access**.

## Target Multi-Account Strategy
1. **Management / Shared Account:** AWS Organizations, billing, and optional shared Terraform state/artifacts.
2. **Development Account (`dev`):** `infrastructure/terraform/environments/dev/`
3. **Staging Account (`staging`):** `infrastructure/terraform/environments/staging/`
4. **Production Account (`production`):** `infrastructure/terraform/environments/production/`

## Single-Account Bootstrap Fallback
If separate AWS accounts are not yet provisioned, `dev`, `staging`, and `production` can be bootstrapped in one AWS account using separate state keys (`environments/{dev,staging,production}/terraform.tfstate`), separate VPC CIDRs (`10.10.0.0/16`, `10.20.0.0/16`, `10.30.0.0/16`), and `create_oidc_provider = false` on `staging`/`production` referencing `existing_oidc_provider_arn`.
