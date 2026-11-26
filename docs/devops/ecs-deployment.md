# ECS Fargate Deployment

**Status:** Implemented in `infrastructure/terraform/modules/ecs/` and `.github/workflows/_reusable-ecs-deploy.yml` | **Not yet deployed**.

## Deployment Lifecycle
1. Build & Trivy-scan container image in GitHub Actions.
2. Push immutable `sha-<commit>` tag to ECR and capture `@sha256:...` digest.
3. If `run_migrations: true` (`laravel-deploy.yml`), register new `laravel-migrate` task definition and run `aws ecs run-task`. Fail fast if exit code != 0.
4. Register new service task definition with the immutable image digest and call `aws ecs update-service`.
5. Wait for `aws ecs wait services-stable`; ECS Deployment Circuit Breaker automatically rolls back unhealthy tasks.
6. Run post-deployment HTTP smoke tests.
