variable "route53_zone_id" {
  type    = string
  default = ""
}

variable "api_domain_name" {
  description = "API FQDN (e.g., api.example.com). Leave empty if domain is not yet assigned."
  type        = string
  default     = ""
}

variable "alb_dns_name" {
  type = string
}

variable "alb_zone_id" {
  type = string
}
