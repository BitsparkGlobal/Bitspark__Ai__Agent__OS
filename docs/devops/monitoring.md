# Monitoring & Observability

**Status:** Implemented in `infrastructure/terraform/modules/monitoring/` | **Not yet deployed**.

## CloudWatch & Alerts
- **Log Groups:** `/ecs/abos-<env>/{laravel-api,laravel-worker,laravel-migrate,python-ai,temporal-worker}` and `/aws/vpc/abos-<env>/flow-logs` (KMS-encrypted).
- **Dashboard:** `abos-<env>-overview` (ALB Requests/5xx, ECS CPU/Memory).
- **Alarms (SNS Topic `abos-<env>-ops-alerts`):**
  - ALB `HTTPCode_Target_5XX_Count > 10`
  - ALB `TargetResponseTime p95 > 2.0s`
  - RDS `FreeStorageSpace < 5 GB`
  - ECS `laravel-api` `CPUUtilization > 85%`
  - AWS Budget actual spend > 80% of monthly threshold.
- **Correlation IDs:** `X-Correlation-ID` propagated across Next.js -> Laravel -> Python AI -> Temporal.
