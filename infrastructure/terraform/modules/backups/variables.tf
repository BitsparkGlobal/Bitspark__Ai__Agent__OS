variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "rds_arn" {
  type = string
}

variable "retention_days" {
  type    = number
  default = 30
}
