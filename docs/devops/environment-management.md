# Environment Management

**Status:** Implemented in `infrastructure/terraform/environments/{dev,staging,production}/` | **Not yet deployed**.

| Setting | `dev` | `staging` | `production` |
| --- | --- | --- | --- |
| VPC CIDR | `10.10.0.0/16` | `10.20.0.0/16` | `10.30.0.0/16` |
| NAT Gateways | 1 | 1 | 2 (Multi-AZ HA) |
| Interface VPC Endpoints | Off (cost-saved) | On | On |
| RDS Instance | `db.t4g.micro` (Single-AZ) | `db.t4g.small` (Single-AZ) | `db.r6g.large` (Multi-AZ) |
| RDS Deletion Protection | Off | Off | On |
| Redis Cluster | `cache.t4g.micro` (1 node) | `cache.t4g.small` (1 node) | `cache.r6g.large` (2 nodes, Multi-AZ) |
| Log Retention | 14 days | 30 days | 90 days |
| Monthly Budget Alert | \$150 | \$400 | \$2,000 |
