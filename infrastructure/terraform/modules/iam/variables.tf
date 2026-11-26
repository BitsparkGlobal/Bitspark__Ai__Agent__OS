variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "secret_arns" {
  type = list(string)
}

variable "app_bucket_arn" {
  type = string
}

variable "rag_bucket_arn" {
  type = string
}
