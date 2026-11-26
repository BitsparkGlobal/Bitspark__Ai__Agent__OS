output "alb_dns_name" {
  value = module.load_balancer.alb_dns_name
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "github_deploy_app_role_arn" {
  value = module.oidc.github_deploy_app_role_arn
}

output "github_deploy_infra_role_arn" {
  value = module.oidc.github_deploy_infra_role_arn
}

output "sns_alerts_topic_arn" {
  value = module.monitoring.sns_alerts_topic_arn
}
