# Terraform Operations Guide

**Status:** Implemented in `infrastructure/terraform/` | **Not yet validated locally** (`terraform` CLI not installed on this machine; validated in `.github/workflows/ci-infrastructure.yml`).

## Bootstrap (One-Time per AWS Account)
```bash
cd infrastructure/terraform/bootstrap
terraform init
terraform apply
```
Note the output `tfstate_bucket_name`, then update `environments/<env>/terraform.tfvars`.

## Environment Plan & Apply
```bash
cd infrastructure/terraform/environments/dev
terraform init -backend-config="bucket=<tfstate_bucket_name>"
terraform plan
```
Production applies are restricted to `.github/workflows/infrastructure-apply.yml` with GitHub Environment approval.
