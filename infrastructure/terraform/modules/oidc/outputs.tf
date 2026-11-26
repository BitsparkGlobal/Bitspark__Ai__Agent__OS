output "github_deploy_app_role_arn" {
  value = aws_iam_role.github_deploy_app.arn
}

output "github_deploy_infra_role_arn" {
  value = aws_iam_role.github_deploy_infra.arn
}
