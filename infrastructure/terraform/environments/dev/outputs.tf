output "alb_dns_name" { value = module.stack.alb_dns_name }
output "ecr_repository_urls" { value = module.stack.ecr_repository_urls }
output "ecs_cluster_name" { value = module.stack.ecs_cluster_name }
output "github_deploy_app_role_arn" { value = module.stack.github_deploy_app_role_arn }
output "github_deploy_infra_role_arn" { value = module.stack.github_deploy_infra_role_arn }
