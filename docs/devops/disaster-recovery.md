# Disaster Recovery

**Status:** Backup infrastructure implemented in `modules/rds/` and `modules/backups/` | **Pending production DR drill**.

## Backup Configuration
- **RDS PostgreSQL:** Automated daily snapshots (7 days dev, 14 days staging, 30 days production) + AWS Backup daily vault (`abos-<env>-backup-vault`) with KMS encryption.
- **Production HA:** Multi-AZ RDS + Multi-AZ ElastiCache Redis + 2 NAT Gateways across 2+ AZs.
- **S3:** Versioning enabled on all buckets with 90-day noncurrent version retention.

## Recovery Targets & Procedure
- **RDS Point-in-Time Recovery (PITR):** Restore to a new RDS instance from the latest restorable time, verify data integrity, update Secrets Manager/parameter endpoints, and redeploy ECS services.
