# Database Migration Strategy

**Status:** Implemented in `modules/ecs/` (`laravel-migrate` task definition) and `.github/workflows/_reusable-ecs-deploy.yml`.

## Controlled Execution Sequence
1. Build and scan immutable `abos-laravel-api` image; push to ECR and capture `@sha256:...` digest.
2. Register `abos-<env>-laravel-migrate` task definition with the new image digest.
3. Execute `aws ecs run-task` (single instance) and wait for `tasks-stopped`.
4. Verify container `exitCode == 0`. **If non-zero, deployment halts immediately** — new `laravel-api` tasks are never rolled out.
5. Follow expand-and-contract patterns for zero-downtime backward-compatible schema changes; never rely on destructive automatic `migrate:rollback` in production.
