output "secret_arns" {
  value = { for k, v in aws_secretsmanager_secret.this : k => v.arn }
}

output "secret_arns_list" {
  value = [for v in aws_secretsmanager_secret.this : v.arn]
}
