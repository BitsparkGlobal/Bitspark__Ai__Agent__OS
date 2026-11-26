variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "create_oidc_provider" {
  type    = bool
  default = true
}

variable "existing_oidc_provider_arn" {
  type    = string
  default = ""
}

variable "github_repository" {
  description = "GitHub repository in owner/repo format"
  type        = string
}

variable "github_environment_name" {
  description = "GitHub Environment name (development, staging, production)"
  type        = string
}

variable "ecr_repository_arns" {
  type = list(string)
}

variable "ecs_pass_role_arns" {
  type = list(string)
}

variable "tfstate_bucket_name" {
  type = string
}
