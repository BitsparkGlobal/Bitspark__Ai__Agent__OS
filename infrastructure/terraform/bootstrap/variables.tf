variable "aws_region" {
  description = "Primary AWS region for Terraform state bucket"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project slug used in resource naming"
  type        = string
  default     = "abos"
}

variable "environment" {
  description = "Target environment name (dev, staging, production, or shared)"
  type        = string
  default     = "shared"
}
