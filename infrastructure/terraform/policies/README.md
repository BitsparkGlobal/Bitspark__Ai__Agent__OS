# Terraform & IAM Policy Guardrails

This directory stores security and compliance policy definitions for ABOS AWS infrastructure.

- **No Static Keys:** GitHub Actions uses OIDC (`token.actions.githubusercontent.com`) with environment-scoped IAM roles.
- **No Public Databases:** RDS PostgreSQL and ElastiCache Redis are placed in isolated/private subnets with `publicly_accessible = false`.
- **AI Isolation:** `python-ai` security group and IAM task role have zero access to RDS or DB credentials.
- **Immutable Images:** All ECR repositories enforce `image_tag_mutability = "IMMUTABLE"`.
- **TLS Everywhere:** S3 bucket policies deny `aws:SecureTransport = false`; RDS enforces `rds.force_ssl = 1`; ALB redirects HTTP (80) to HTTPS (443) when ACM certificate is configured.
