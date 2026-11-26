# Troubleshooting Guide

**Status:** Reference runbook.

## Common Issues
- **ECS Task Fails Health Check:** Check CloudWatch Logs `/ecs/abos-<env>/<service>`, verify Secrets Manager ARNs (`APP_KEY`, `DB_USERNAME`, `DB_PASSWORD`), and confirm security groups allow ALB -> `8080` (`laravel-api`).
- **Migration Task Fails:** Inspect `/ecs/abos-<env>/laravel-migrate` logs. Deployment is intentionally halted; fix the migration before re-running.
- **OIDC Authentication Error in GitHub Actions:** Verify `github_repository` and `github_environment_name` in Terraform `oidc` module match the exact GitHub repo (`owner/repo`) and Environment name (`development`, `staging`, `production`).
