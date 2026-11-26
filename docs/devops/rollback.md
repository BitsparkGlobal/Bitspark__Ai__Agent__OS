# Rollback Procedure

**Status:** Documented & ECS Circuit Breaker configured | **Pending production verification**.

## Automatic Rollback
ECS services (`laravel-api`, `laravel-worker`, `python-ai`, `temporal-worker`) enable `deployment_circuit_breaker { enable = true, rollback = true }`. Failed health checks automatically revert the ECS service to the previous stable task definition.

## Manual Rollback
1. Identify the last known-good task definition revision in ECS (`aws ecs list-task-definitions --family-prefix abos-production-laravel-api --sort DESC`).
2. Update service:
   ```bash
   aws ecs update-service --cluster abos-production-cluster --service abos-production-laravel-api --task-definition abos-production-laravel-api:<GOOD_REV>
   aws ecs wait services-stable --cluster abos-production-cluster --services abos-production-laravel-api
   ```
3. **Database Note:** Restoring an old container does **not** roll back database state or external side effects. Use expand-and-contract migrations or RDS point-in-time recovery if data corruption occurred.
