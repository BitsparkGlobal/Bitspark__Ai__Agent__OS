locals {
  name_prefix = "${var.project_name}-${var.environment}"

  ecs_assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ecs-tasks.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

# 1. ECS Task Execution Role (shared by Fargate agent to pull images & inject secrets)
resource "aws_iam_role" "ecs_task_execution" {
  name               = "${local.name_prefix}-ecs-execution-role"
  assume_role_policy = local.ecs_assume_role_policy
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_base" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "ecs_task_execution_secrets" {
  name = "${local.name_prefix}-ecs-exec-secrets"
  role = aws_iam_role.ecs_task_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "kms:Decrypt"
        ]
        Resource = concat(var.secret_arns, [var.kms_key_arn])
      }
    ]
  })
}

# 2. Laravel API Task Role
resource "aws_iam_role" "laravel_api" {
  name               = "${local.name_prefix}-laravel-api-task-role"
  assume_role_policy = local.ecs_assume_role_policy
}

resource "aws_iam_role_policy" "laravel_api" {
  name = "${local.name_prefix}-laravel-api-policy"
  role = aws_iam_role.laravel_api.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AppStorageS3"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.app_bucket_arn,
          "${var.app_bucket_arn}/*"
        ]
      },
      {
        Sid    = "KMSForS3"
        Effect = "Allow"
        Action = [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ]
        Resource = [var.kms_key_arn]
      }
    ]
  })
}

# 3. Laravel Worker Task Role
resource "aws_iam_role" "laravel_worker" {
  name               = "${local.name_prefix}-laravel-worker-task-role"
  assume_role_policy = local.ecs_assume_role_policy
}

resource "aws_iam_role_policy" "laravel_worker" {
  name = "${local.name_prefix}-laravel-worker-policy"
  role = aws_iam_role.laravel_worker.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AppStorageS3"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.app_bucket_arn,
          "${var.app_bucket_arn}/*"
        ]
      },
      {
        Sid    = "KMSForS3"
        Effect = "Allow"
        Action = [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ]
        Resource = [var.kms_key_arn]
      }
    ]
  })
}

# 4. Python AI Service Task Role (NO RDS/DB secrets access; read-only knowledge S3)
resource "aws_iam_role" "python_ai" {
  name               = "${local.name_prefix}-python-ai-task-role"
  assume_role_policy = local.ecs_assume_role_policy
}

resource "aws_iam_role_policy" "python_ai" {
  name = "${local.name_prefix}-python-ai-policy"
  role = aws_iam_role.python_ai.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "KnowledgeBucketReadOnly"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.rag_bucket_arn,
          "${var.rag_bucket_arn}/*"
        ]
      },
      {
        Sid      = "KMSDecrypt"
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = [var.kms_key_arn]
      }
    ]
  })
}

# 5. Temporal Worker Task Role
resource "aws_iam_role" "temporal_worker" {
  name               = "${local.name_prefix}-temporal-worker-task-role"
  assume_role_policy = local.ecs_assume_role_policy
}
