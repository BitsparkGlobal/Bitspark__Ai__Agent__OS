data "aws_caller_identity" "current" {}

module "kms" {
  source                  = "../kms"
  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  account_id              = data.aws_caller_identity.current.account_id
  deletion_window_in_days = var.environment == "production" ? 30 : 7
}

module "networking" {
  source                     = "../networking"
  project_name               = var.project_name
  environment                = var.environment
  aws_region                 = var.aws_region
  vpc_cidr                   = var.vpc_cidr
  availability_zones         = var.availability_zones
  nat_gateway_count          = var.nat_gateway_count
  enable_interface_endpoints = var.enable_interface_endpoints
  flow_logs_retention_days   = var.log_retention_days
  kms_key_arn                = module.kms.kms_key_arn
}

module "security" {
  source       = "../security"
  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.networking.vpc_id
}

module "s3" {
  source         = "../s3"
  project_name   = var.project_name
  environment    = var.environment
  account_id     = data.aws_caller_identity.current.account_id
  kms_key_arn    = module.kms.kms_key_arn
  elb_account_id = var.elb_account_id
}

module "secrets" {
  source       = "../secrets"
  project_name = var.project_name
  environment  = var.environment
  kms_key_arn  = module.kms.kms_key_arn
}

module "rds" {
  source                 = "../rds"
  project_name           = var.project_name
  environment            = var.environment
  isolated_db_subnet_ids = module.networking.isolated_db_subnet_ids
  rds_sg_id              = module.security.rds_sg_id
  kms_key_arn            = module.kms.kms_key_arn
  instance_class         = var.rds_instance_class
  allocated_storage      = var.rds_allocated_storage
  max_allocated_storage  = var.rds_max_allocated_storage
  multi_az               = var.rds_multi_az
  backup_retention_days  = var.rds_backup_retention_days
  deletion_protection    = var.environment == "production"
}

module "redis" {
  source                 = "../redis"
  project_name           = var.project_name
  environment            = var.environment
  private_app_subnet_ids = module.networking.private_app_subnet_ids
  redis_sg_id            = module.security.redis_sg_id
  kms_key_arn            = module.kms.kms_key_arn
  node_type              = var.redis_node_type
  num_cache_clusters     = var.redis_num_cache_clusters
}

module "backups" {
  source         = "../backups"
  project_name   = var.project_name
  environment    = var.environment
  kms_key_arn    = module.kms.kms_key_arn
  rds_arn        = module.rds.rds_arn
  retention_days = var.rds_backup_retention_days
}

module "iam" {
  source         = "../iam"
  project_name   = var.project_name
  environment    = var.environment
  kms_key_arn    = module.kms.kms_key_arn
  secret_arns    = concat(module.secrets.secret_arns_list, [module.rds.master_user_secret_arn])
  app_bucket_arn = module.s3.app_bucket_arn
  rag_bucket_arn = module.s3.rag_bucket_arn
}

module "ecr" {
  source       = "../ecr"
  project_name = var.project_name
  environment  = var.environment
  kms_key_arn  = module.kms.kms_key_arn
}

module "oidc" {
  source                     = "../oidc"
  project_name               = var.project_name
  environment                = var.environment
  aws_region                 = var.aws_region
  account_id                 = data.aws_caller_identity.current.account_id
  create_oidc_provider       = var.create_oidc_provider
  existing_oidc_provider_arn = var.existing_oidc_provider_arn
  github_repository          = var.github_repository
  github_environment_name    = var.github_environment_name
  ecr_repository_arns        = module.ecr.repository_arns
  ecs_pass_role_arns         = module.iam.all_ecs_role_arns
  tfstate_bucket_name        = var.tfstate_bucket_name
}

module "load_balancer" {
  source            = "../load-balancer"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  logs_bucket_name  = module.s3.logs_bucket_name
  certificate_arn   = module.dns.certificate_arn
}

module "dns" {
  source          = "../dns"
  route53_zone_id = var.route53_zone_id
  api_domain_name = var.api_domain_name
  alb_dns_name    = module.load_balancer.alb_dns_name
  alb_zone_id     = module.load_balancer.alb_zone_id
}

module "waf" {
  source       = "../waf"
  project_name = var.project_name
  environment  = var.environment
  alb_arn      = module.load_balancer.alb_arn
}

module "ecs" {
  source                        = "../ecs"
  project_name                  = var.project_name
  environment                   = var.environment
  aws_region                    = var.aws_region
  vpc_id                        = module.networking.vpc_id
  private_app_subnet_ids        = module.networking.private_app_subnet_ids
  kms_key_arn                   = module.kms.kms_key_arn
  ecs_task_execution_role_arn   = module.iam.ecs_task_execution_role_arn
  laravel_api_task_role_arn     = module.iam.laravel_api_task_role_arn
  laravel_worker_task_role_arn  = module.iam.laravel_worker_task_role_arn
  python_ai_task_role_arn       = module.iam.python_ai_task_role_arn
  temporal_worker_task_role_arn = module.iam.temporal_worker_task_role_arn
  laravel_api_sg_id             = module.security.laravel_api_sg_id
  laravel_worker_sg_id          = module.security.laravel_worker_sg_id
  python_ai_sg_id               = module.security.python_ai_sg_id
  temporal_worker_sg_id         = module.security.temporal_worker_sg_id
  laravel_target_group_arn      = module.load_balancer.laravel_target_group_arn
  ecr_repository_urls           = module.ecr.repository_urls
  secret_arns                   = module.secrets.secret_arns
  rds_master_secret_arn         = module.rds.master_user_secret_arn
  rds_address                   = module.rds.rds_address
  db_name                       = "abos"
  redis_endpoint                = module.redis.redis_primary_endpoint
  app_bucket_name               = module.s3.app_bucket_name
  rag_bucket_name               = module.s3.rag_bucket_name
  log_retention_days            = var.log_retention_days
  laravel_api_cpu               = var.laravel_api_cpu
  laravel_api_memory            = var.laravel_api_memory
  laravel_api_desired_count     = var.laravel_api_desired_count
  laravel_api_max_count         = var.laravel_api_max_count
  python_ai_cpu                 = var.python_ai_cpu
  python_ai_memory              = var.python_ai_memory
  python_ai_desired_count       = var.python_ai_desired_count
  worker_cpu                    = var.worker_cpu
  worker_memory                 = var.worker_memory
  worker_desired_count          = var.worker_desired_count
}

module "monitoring" {
  source                   = "../monitoring"
  project_name             = var.project_name
  environment              = var.environment
  aws_region               = var.aws_region
  kms_key_arn              = module.kms.kms_key_arn
  alb_arn_suffix           = module.load_balancer.alb_arn_suffix
  ecs_cluster_name         = module.ecs.cluster_name
  laravel_api_service_name = module.ecs.laravel_api_service_name
  monthly_budget_usd       = var.monthly_budget_usd
}
