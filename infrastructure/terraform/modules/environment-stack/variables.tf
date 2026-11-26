variable "project_name" { type = string }
variable "environment" { type = string }
variable "aws_region" { type = string }
variable "vpc_cidr" { type = string }
variable "availability_zones" { type = list(string) }
variable "nat_gateway_count" { type = number }
variable "enable_interface_endpoints" { type = bool }
variable "log_retention_days" { type = number }
variable "elb_account_id" { type = string }

variable "rds_instance_class" { type = string }
variable "rds_allocated_storage" { type = number }
variable "rds_max_allocated_storage" { type = number }
variable "rds_multi_az" { type = bool }
variable "rds_backup_retention_days" { type = number }

variable "redis_node_type" { type = string }
variable "redis_num_cache_clusters" { type = number }

variable "create_oidc_provider" { type = bool }
variable "existing_oidc_provider_arn" { type = string }
variable "github_repository" { type = string }
variable "github_environment_name" { type = string }
variable "tfstate_bucket_name" { type = string }

variable "route53_zone_id" { type = string }
variable "api_domain_name" { type = string }

variable "laravel_api_cpu" { type = string }
variable "laravel_api_memory" { type = string }
variable "laravel_api_desired_count" { type = number }
variable "laravel_api_max_count" { type = number }
variable "python_ai_cpu" { type = string }
variable "python_ai_memory" { type = string }
variable "python_ai_desired_count" { type = number }
variable "worker_cpu" { type = string }
variable "worker_memory" { type = string }
variable "worker_desired_count" { type = number }
variable "monthly_budget_usd" { type = number }
