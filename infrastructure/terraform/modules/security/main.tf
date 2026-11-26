locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# 1. Public Application Load Balancer Security Group
resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb-sg"
  description = "Allow inbound HTTPS/HTTP to ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP redirect to HTTPS"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound to VPC services"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-alb-sg" }
}

# 2. Laravel API ECS Service Security Group
resource "aws_security_group" "laravel_api" {
  name        = "${local.name_prefix}-laravel-api-sg"
  description = "Allow HTTP from ALB and Temporal workers to Laravel API"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Outbound to internal services and AWS APIs"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-laravel-api-sg" }
}

# 3. Laravel Queue Worker Security Group
resource "aws_security_group" "laravel_worker" {
  name        = "${local.name_prefix}-laravel-worker-sg"
  description = "Laravel queue workers (no inbound traffic)"
  vpc_id      = var.vpc_id

  egress {
    description = "Outbound to DB, Redis, Python AI, and AWS APIs"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-laravel-worker-sg" }
}

# 4. Temporal Worker Security Group
resource "aws_security_group" "temporal_worker" {
  name        = "${local.name_prefix}-temporal-worker-sg"
  description = "Temporal workers (no inbound traffic)"
  vpc_id      = var.vpc_id

  egress {
    description = "Outbound to Temporal Cloud (7233), Laravel API, Python AI"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-temporal-worker-sg" }
}

# Allow Temporal workers to call Laravel API internal endpoints
resource "aws_security_group_rule" "laravel_api_from_temporal" {
  type                     = "ingress"
  from_port                = 8080
  to_port                  = 8080
  protocol                 = "tcp"
  security_group_id        = aws_security_group.laravel_api.id
  source_security_group_id = aws_security_group.temporal_worker.id
  description              = "Internal API calls from Temporal workers"
}

# 5. Python FastAPI AI Service Security Group (Private only)
resource "aws_security_group" "python_ai" {
  name        = "${local.name_prefix}-python-ai-sg"
  description = "Internal Python AI service reachable only by Laravel API, Laravel Workers, and Temporal Workers"
  vpc_id      = var.vpc_id

  ingress {
    description = "FastAPI from Laravel API, Laravel Worker, Temporal Worker"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    security_groups = [
      aws_security_group.laravel_api.id,
      aws_security_group.laravel_worker.id,
      aws_security_group.temporal_worker.id
    ]
  }

  egress {
    description = "Outbound HTTPS to LLM providers and AWS APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-python-ai-sg" }
}

# 6. RDS PostgreSQL Security Group (Strictly Laravel API & Workers — NO Python AI direct DB access)
resource "aws_security_group" "rds" {
  name        = "${local.name_prefix}-rds-sg"
  description = "PostgreSQL access restricted to Laravel API and Laravel Workers"
  vpc_id      = var.vpc_id

  ingress {
    description = "PostgreSQL from Laravel API and Laravel Workers"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [
      aws_security_group.laravel_api.id,
      aws_security_group.laravel_worker.id
    ]
  }

  tags = { Name = "${local.name_prefix}-rds-sg" }
}

# 7. ElastiCache Redis Security Group
resource "aws_security_group" "redis" {
  name        = "${local.name_prefix}-redis-sg"
  description = "Redis access restricted to Laravel API and Laravel Workers"
  vpc_id      = var.vpc_id

  ingress {
    description = "Redis TLS from Laravel API and Laravel Workers"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    security_groups = [
      aws_security_group.laravel_api.id,
      aws_security_group.laravel_worker.id
    ]
  }

  tags = { Name = "${local.name_prefix}-redis-sg" }
}
