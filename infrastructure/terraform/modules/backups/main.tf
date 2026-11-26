locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_backup_vault" "this" {
  name        = "${local.name_prefix}-backup-vault"
  kms_key_arn = var.kms_key_arn
}

resource "aws_iam_role" "backup" {
  name = "${local.name_prefix}-aws-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "backup.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_plan" "this" {
  name = "${local.name_prefix}-daily-backup"

  rule {
    rule_name         = "daily-rds-backup"
    target_vault_name = aws_backup_vault.this.name
    schedule          = "cron(0 2 * * ? *)"

    lifecycle {
      delete_after = var.retention_days
    }
  }
}

resource "aws_backup_selection" "rds" {
  iam_role_arn = aws_iam_role.backup.arn
  name         = "${local.name_prefix}-rds-selection"
  plan_id      = aws_backup_plan.this.id
  resources    = [var.rds_arn]
}
