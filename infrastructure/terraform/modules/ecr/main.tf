locals {
  name_prefix = "${var.project_name}-${var.environment}"
  repositories = toset([
    "abos-laravel-api",
    "abos-python-ai",
    "abos-laravel-worker",
    "abos-temporal-worker"
  ])
}

resource "aws_ecr_repository" "services" {
  for_each = local.repositories

  name                 = "${var.environment}/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = var.environment == "dev"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.kms_key_arn
  }

  tags = {
    Service = each.key
  }
}

resource "aws_ecr_lifecycle_policy" "services" {
  for_each   = aws_ecr_repository.services
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images older than 7 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 7
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Retain last ${var.max_image_count} tagged images for rollback"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["sha-", "v", "release-"]
          countType     = "imageCountMoreThan"
          countNumber   = var.max_image_count
        }
        action = { type = "expire" }
      }
    ]
  })
}
