variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "account_id" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "elb_account_id" {
  description = "Regional AWS ELB service account ID for ALB access logs"
  type        = string
  default     = "127311923021" # us-east-1 default; override per region
}
