variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  type = list(string)
}

variable "nat_gateway_count" {
  description = "Number of NAT Gateways (1 for cost-optimized dev, >=2 for production HA)"
  type        = number
  default     = 1
}

variable "enable_interface_endpoints" {
  description = "Provision VPC Interface Endpoints for ECR, Logs, Secrets Manager"
  type        = bool
  default     = false
}

variable "flow_logs_retention_days" {
  type    = number
  default = 30
}

variable "kms_key_arn" {
  type = string
}
