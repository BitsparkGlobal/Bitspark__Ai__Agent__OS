locals {
  name_prefix = "${var.project_name}-${var.environment}"
  services    = toset(["laravel-api", "laravel-worker", "laravel-migrate", "python-ai", "temporal-worker"])
}

resource "aws_ecs_cluster" "this" {
  name = "${local.name_prefix}-cluster"

  setting {
    name  = "containerInsights"
    value = var.enable_container_insights ? "enabled" : "disabled"
  }
}

resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name       = aws_ecs_cluster.this.name
  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
    base              = 1
  }
}

resource "aws_service_discovery_private_dns_namespace" "this" {
  name        = "${var.environment}.abos.local"
  description = "Private service discovery namespace for ${local.name_prefix}"
  vpc         = var.vpc_id
}

resource "aws_service_discovery_service" "python_ai" {
  name = "python-ai"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.this.id
    dns_records {
      ttl  = 10
      type = "A"
    }
    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }
}

resource "aws_service_discovery_service" "laravel_api" {
  name = "laravel-api"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.this.id
    dns_records {
      ttl  = 10
      type = "A"
    }
    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }
}

resource "aws_cloudwatch_log_group" "ecs" {
  for_each          = local.services
  name              = "/ecs/${local.name_prefix}/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
}

# 1. Laravel API Task Definition & Service
resource "aws_ecs_task_definition" "laravel_api" {
  family                   = "${local.name_prefix}-laravel-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.laravel_api_cpu
  memory                   = var.laravel_api_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.laravel_api_task_role_arn

  container_definitions = jsonencode([
    {
      name      = "laravel-api"
      image     = "${var.ecr_repository_urls["abos-laravel-api"]}:${var.initial_image_tag}"
      essential = true
      portMappings = [
        { containerPort = 8080, hostPort = 8080, protocol = "tcp" }
      ]
      environment = [
        { name = "APP_ENV", value = var.environment == "production" ? "production" : var.environment },
        { name = "APP_DEBUG", value = "false" },
        { name = "DB_CONNECTION", value = "pgsql" },
        { name = "DB_HOST", value = var.rds_address },
        { name = "DB_PORT", value = "5432" },
        { name = "DB_DATABASE", value = var.db_name },
        { name = "DB_SSLMODE", value = "require" },
        { name = "REDIS_HOST", value = var.redis_endpoint },
        { name = "REDIS_PORT", value = "6379" },
        { name = "REDIS_SCHEME", value = "tls" },
        { name = "CACHE_STORE", value = "redis" },
        { name = "QUEUE_CONNECTION", value = "redis" },
        { name = "SESSION_DRIVER", value = "redis" },
        { name = "FILESYSTEM_DISK", value = "s3" },
        { name = "AWS_BUCKET", value = var.app_bucket_name },
        { name = "AWS_DEFAULT_REGION", value = var.aws_region },
        { name = "PYTHON_AI_URL", value = "http://python-ai.${var.environment}.abos.local:8000" }
      ]
      secrets = [
        { name = "APP_KEY", valueFrom = "${var.secret_arns["laravel-app"]}:APP_KEY::" },
        { name = "DB_USERNAME", valueFrom = "${var.rds_master_secret_arn}:username::" },
        { name = "DB_PASSWORD", valueFrom = "${var.rds_master_secret_arn}:password::" }
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "curl -fsS http://localhost:8080/api/health/live || exit 1"]
        interval    = 15
        timeout     = 5
        retries     = 3
        startPeriod = 30
      }
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs["laravel-api"].name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

resource "aws_ecs_service" "laravel_api" {
  name                              = "${local.name_prefix}-laravel-api"
  cluster                           = aws_ecs_cluster.this.id
  task_definition                   = aws_ecs_task_definition.laravel_api.arn
  desired_count                     = var.laravel_api_desired_count
  launch_type                       = "FARGATE"
  health_check_grace_period_seconds = 60

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [var.laravel_api_sg_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.laravel_target_group_arn
    container_name   = "laravel-api"
    container_port   = 8080
  }

  service_registries {
    registry_arn = aws_service_discovery_service.laravel_api.arn
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}

# 2. Dedicated Laravel Migration Task Definition (run via aws ecs run-task before service deploy)
resource "aws_ecs_task_definition" "laravel_migrate" {
  family                   = "${local.name_prefix}-laravel-migrate"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.laravel_worker_task_role_arn

  container_definitions = jsonencode([
    {
      name      = "laravel-migrate"
      image     = "${var.ecr_repository_urls["abos-laravel-api"]}:${var.initial_image_tag}"
      essential = true
      command   = ["php", "artisan", "migrate", "--force", "--no-interaction"]
      environment = [
        { name = "APP_ENV", value = var.environment == "production" ? "production" : var.environment },
        { name = "APP_DEBUG", value = "false" },
        { name = "DB_CONNECTION", value = "pgsql" },
        { name = "DB_HOST", value = var.rds_address },
        { name = "DB_PORT", value = "5432" },
        { name = "DB_DATABASE", value = var.db_name },
        { name = "DB_SSLMODE", value = "require" }
      ]
      secrets = [
        { name = "APP_KEY", valueFrom = "${var.secret_arns["laravel-app"]}:APP_KEY::" },
        { name = "DB_USERNAME", valueFrom = "${var.rds_master_secret_arn}:username::" },
        { name = "DB_PASSWORD", valueFrom = "${var.rds_master_secret_arn}:password::" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs["laravel-migrate"].name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "migrate"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

# 3. Laravel Queue Worker Task Definition & Service
resource "aws_ecs_task_definition" "laravel_worker" {
  family                   = "${local.name_prefix}-laravel-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.worker_cpu
  memory                   = var.worker_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.laravel_worker_task_role_arn

  container_definitions = jsonencode([
    {
      name        = "laravel-worker"
      image       = "${var.ecr_repository_urls["abos-laravel-worker"]}:${var.initial_image_tag}"
      essential   = true
      stopTimeout = 60
      environment = [
        { name = "APP_ENV", value = var.environment == "production" ? "production" : var.environment },
        { name = "APP_DEBUG", value = "false" },
        { name = "DB_CONNECTION", value = "pgsql" },
        { name = "DB_HOST", value = var.rds_address },
        { name = "DB_PORT", value = "5432" },
        { name = "DB_DATABASE", value = var.db_name },
        { name = "DB_SSLMODE", value = "require" },
        { name = "REDIS_HOST", value = var.redis_endpoint },
        { name = "REDIS_PORT", value = "6379" },
        { name = "REDIS_SCHEME", value = "tls" },
        { name = "QUEUE_CONNECTION", value = "redis" },
        { name = "FILESYSTEM_DISK", value = "s3" },
        { name = "AWS_BUCKET", value = var.app_bucket_name },
        { name = "AWS_DEFAULT_REGION", value = var.aws_region },
        { name = "PYTHON_AI_URL", value = "http://python-ai.${var.environment}.abos.local:8000" }
      ]
      secrets = [
        { name = "APP_KEY", valueFrom = "${var.secret_arns["laravel-app"]}:APP_KEY::" },
        { name = "DB_USERNAME", valueFrom = "${var.rds_master_secret_arn}:username::" },
        { name = "DB_PASSWORD", valueFrom = "${var.rds_master_secret_arn}:password::" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs["laravel-worker"].name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

resource "aws_ecs_service" "laravel_worker" {
  name            = "${local.name_prefix}-laravel-worker"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.laravel_worker.arn
  desired_count   = var.worker_desired_count
  launch_type     = "FARGATE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [var.laravel_worker_sg_id]
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}

# 4. Python FastAPI AI Service (Private, Service Discovery only)
resource "aws_ecs_task_definition" "python_ai" {
  family                   = "${local.name_prefix}-python-ai"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.python_ai_cpu
  memory                   = var.python_ai_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.python_ai_task_role_arn

  container_definitions = jsonencode([
    {
      name      = "python-ai"
      image     = "${var.ecr_repository_urls["abos-python-ai"]}:${var.initial_image_tag}"
      essential = true
      portMappings = [
        { containerPort = 8000, hostPort = 8000, protocol = "tcp" }
      ]
      environment = [
        { name = "APP_ENV", value = var.environment },
        { name = "RAG_BUCKET_NAME", value = var.rag_bucket_name },
        { name = "AWS_DEFAULT_REGION", value = var.aws_region }
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "python -c \"import urllib.request; urllib.request.urlopen('http://localhost:8000/internal/health/live')\" || exit 1"]
        interval    = 15
        timeout     = 5
        retries     = 3
        startPeriod = 20
      }
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs["python-ai"].name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

resource "aws_ecs_service" "python_ai" {
  name            = "${local.name_prefix}-python-ai"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.python_ai.arn
  desired_count   = var.python_ai_desired_count
  launch_type     = "FARGATE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [var.python_ai_sg_id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.python_ai.arn
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}

# 5. Temporal Worker Service
resource "aws_ecs_task_definition" "temporal_worker" {
  family                   = "${local.name_prefix}-temporal-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.worker_cpu
  memory                   = var.worker_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.temporal_worker_task_role_arn

  container_definitions = jsonencode([
    {
      name        = "temporal-worker"
      image       = "${var.ecr_repository_urls["abos-temporal-worker"]}:${var.initial_image_tag}"
      essential   = true
      stopTimeout = 60
      environment = [
        { name = "APP_ENV", value = var.environment },
        { name = "LARAVEL_API_URL", value = "http://laravel-api.${var.environment}.abos.local:8080" },
        { name = "PYTHON_AI_URL", value = "http://python-ai.${var.environment}.abos.local:8000" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs["temporal-worker"].name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

resource "aws_ecs_service" "temporal_worker" {
  name            = "${local.name_prefix}-temporal-worker"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.temporal_worker.arn
  desired_count   = var.worker_desired_count
  launch_type     = "FARGATE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_app_subnet_ids
    security_groups  = [var.temporal_worker_sg_id]
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}

# Autoscaling for Laravel API
resource "aws_appautoscaling_target" "laravel_api" {
  max_capacity       = var.laravel_api_max_count
  min_capacity       = var.laravel_api_desired_count
  resource_id        = "service/${aws_ecs_cluster.this.name}/${aws_ecs_service.laravel_api.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "laravel_api_cpu" {
  name               = "${local.name_prefix}-laravel-api-cpu"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.laravel_api.resource_id
  scalable_dimension = aws_appautoscaling_target.laravel_api.scalable_dimension
  service_namespace  = aws_appautoscaling_target.laravel_api.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 65.0
    scale_in_cooldown  = 300
    scale_out_cooldown = 60
  }
}
