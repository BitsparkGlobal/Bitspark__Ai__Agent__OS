variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "alb_sg_id" {
  type = string
}

variable "logs_bucket_name" {
  type = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener (leave empty only during pre-DNS bootstrap)"
  type        = string
  default     = ""
}
