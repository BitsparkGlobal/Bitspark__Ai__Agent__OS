# Security Architecture

**Status:** Implemented across Terraform modules & CI/CD | **Not yet deployed**.

## Controls Implemented
- **Edge:** AWS WAFv2 (`AWSManagedRulesCommonRuleSet`, `KnownBadInputsRuleSet`, `SQLiRuleSet`, IP rate limiting) + ACM TLS 1.3/1.2.
- **Identity:** GitHub OIDC (no static AWS keys), least-privilege ECS task roles, `iam:PassRole` scoped to ECS roles.
- **Data:** KMS CMK encryption for RDS, ElastiCache Redis, S3, ECR, Secrets Manager, and CloudWatch Logs; `rds.force_ssl = 1`; S3 `block_public_acls` + TLS-only bucket policies.
- **AI Isolation:** `python-ai` has no DB security group access and no DB credentials.
- **Supply Chain:** Trivy container & IaC scanning, `composer audit --locked`, `pip-audit`, pinned GitHub Action commit SHAs.
