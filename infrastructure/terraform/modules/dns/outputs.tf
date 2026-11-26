output "certificate_arn" {
  value = var.route53_zone_id != "" && var.api_domain_name != "" ? aws_acm_certificate_validation.api[0].certificate_arn : ""
}
