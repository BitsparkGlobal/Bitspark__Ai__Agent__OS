variable "project_name" { type = string }
variable "environment" { type = string }
variable "aws_region" { type = string }
variable "vpc_id" { type = string }
variable "private_app_subnet_ids" { type = list(string) }
variable "kms_key_arn" { type = string }

variable "ecs_task_execution_role_arn" { type = string }
variable "laravel_api_task_role_arn" { type = string }
variable "laravel_worker_task_role_arn" { type = string }
variable "python_ai_task_role_arn" { type = string }
variable "temporal_worker_task_role_arn" { type = string }

variable "laravel_api_sg_id" { type = string }
variable "laravel_worker_sg_id" { type = string }
variable "python_ai_sg_id" { type = string }
variable "temporal_worker_sg_id" { type = string }

variable "laravel_target_group_arn" { type = string }
variable "ecr_repository_urls" { type = map(string) }
variable "secret_arns" { type = map(string) }
variable "rds_master_secret_arn" { type = string }
variable "rds_address" { type = string }
variable "db_name" { type = string }
variable "redis_endpoint" { type = string }
variable "app_bucket_name" { type = string }
variable "rag_bucket_name" { type = string }

variable "initial_image_tag" {
  type    = string
  default = "bootstrap-placeholder"
}

variable "enable_container_insights" {
  type    = bool
  default = true
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "laravel_api_cpu" {
  type    = string
  default = "512"
}
variable "laravel_api_memory" {
  type    = string
  default = "1024"
}
variable "laravel_api_desired_count" {
  type    = number
  default = 1
}
variable "laravel_api_max_count" {
  type    = number
  default = 6
}

variable "python_ai_cpu" {
  type    = string
  default = "512"
}
variable "python_ai_memory" {
  type    = string
  default = "1024"
}
variable "python_ai_desired_count" {
  type    = number
  default = 1
}

variable "worker_cpu" {
  type    = string
  default = "256"
}
variable "worker_memory" {
  type    = string
  default = "512"
}
variable "worker_desired_count" {
  type    = number
  default = 1
}
