variable "project_name" {
  type    = string
  default = "abos"
}
variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.10.0.0/16"
}
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}
variable "elb_account_id" {
  type    = string
  default = "127311923021"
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
  description = "GitHub repository (owner/repo)"
  type        = string
}
variable "tfstate_bucket_name" {
  description = "S3 bucket created by bootstrap/"
  type        = string
}
variable "route53_zone_id" {
  type    = string
  default = ""
}
variable "api_domain_name" {
  type    = string
  default = ""
}
