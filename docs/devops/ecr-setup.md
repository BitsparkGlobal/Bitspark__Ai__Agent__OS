# Amazon ECR Setup

**Status:** Implemented in `infrastructure/terraform/modules/ecr/` | **Not yet deployed**.

## Repositories
- `<env>/abos-laravel-api`
- `<env>/abos-python-ai`
- `<env>/abos-laravel-worker`
- `<env>/abos-temporal-worker`

## Controls
- **Immutable Tags:** `image_tag_mutability = "IMMUTABLE"`; CI/CD pushes `sha-<commit>` tags and deploys exact `@sha256:...` digests.
- **Scanning & Encryption:** `scan_on_push = true` + Trivy scan in CI; KMS CMK encryption.
- **Lifecycle Policy:** Expires untagged images after 7 days; retains last 25 tagged release images for rollback.
