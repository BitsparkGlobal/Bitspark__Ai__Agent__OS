terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  backend "s3" {
    key          = "environments/staging/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "staging"
      ManagedBy   = "Terraform"
      CostCenter  = "engineering-staging"
    }
  }
}

module "stack" {
  source = "../../modules/environment-stack"

  project_name               = var.project_name
  environment                = "staging"
  aws_region                 = var.aws_region
  vpc_cidr                   = var.vpc_cidr
  availability_zones         = var.availability_zones
  nat_gateway_count          = 1
  enable_interface_endpoints = true
  log_retention_days         = 30
  elb_account_id             = var.elb_account_id

  rds_instance_class        = "db.t4g.small"
  rds_allocated_storage     = 30
  rds_max_allocated_storage = 100
  rds_multi_az              = false
  rds_backup_retention_days = 14

  redis_node_type          = "cache.t4g.small"
  redis_num_cache_clusters = 1

  create_oidc_provider       = var.create_oidc_provider
  existing_oidc_provider_arn = var.existing_oidc_provider_arn
  github_repository          = var.github_repository
  github_environment_name    = "staging"
  tfstate_bucket_name        = var.tfstate_bucket_name

  route53_zone_id = var.route53_zone_id
  api_domain_name = var.api_domain_name

  laravel_api_cpu           = "512"
  laravel_api_memory        = "1024"
  laravel_api_desired_count = 2
  laravel_api_max_count     = 4
  python_ai_cpu             = "1024"
  python_ai_memory          = "2048"
  python_ai_desired_count   = 1
  worker_cpu                = "512"
  worker_memory             = "1024"
  worker_desired_count      = 1
  monthly_budget_usd        = 400
}
