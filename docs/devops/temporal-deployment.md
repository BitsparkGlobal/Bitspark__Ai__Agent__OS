# Temporal Workflow Deployment

**Status:** Implemented (`services/temporal-worker/`, `docker/temporal-worker/`, `ci-temporal-worker.yml`, `temporal-worker-deploy.yml`).

## Architecture Decision: Temporal Cloud + ECS Fargate Workers
- **Server:** Temporal Cloud is the recommended initial control plane to avoid operating Cassandra/PostgreSQL + Elasticsearch Temporal server clusters prematurely.
- **Workers:** Stateless `abos-temporal-worker` containers run on ECS Fargate in private subnets, polling Temporal Cloud over mTLS (credentials stored in AWS Secrets Manager `abos/<env>/temporal-cloud`) and invoking internal Laravel API / Python AI endpoints.
- **Health:** Worker updates `/tmp/worker_heartbeat` every 15s for ECS container `HEALTHCHECK`.
