variable "project_name" { type = string }
variable "environment" { type = string }
variable "aws_region" { type = string }
variable "kms_key_arn" { type = string }
variable "alb_arn_suffix" { type = string }
variable "ecs_cluster_name" { type = string }
variable "laravel_api_service_name" { type = string }
variable "monthly_budget_usd" {
  type    = number
  default = 200
}
