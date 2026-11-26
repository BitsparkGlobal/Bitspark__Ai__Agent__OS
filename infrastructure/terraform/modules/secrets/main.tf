locals {
  name_prefix = "${var.project_name}/${var.environment}"
  secret_names = toset([
    "laravel-app",
    "db-credentials",
    "redis-auth",
    "python-ai",
    "temporal-cloud"
  ])
}

resource "aws_secretsmanager_secret" "this" {
  for_each                = local.secret_names
  name                    = "${local.name_prefix}/${each.key}"
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = var.environment == "dev" ? 0 : 30

  tags = {
    SecretScope = each.key
  }
}
