terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  backend "s3" {
    # Configure via -backend-config or backend.hcl after running bootstrap/
    key          = "environments/dev/terraform.tfstate"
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
      Environment = "dev"
      ManagedBy   = "Terraform"
      CostCenter  = "engineering-dev"
    }
  }
}

module "stack" {
  source = "../../modules/environment-stack"

  project_name               = var.project_name
  environment                = "dev"
  aws_region                 = var.aws_region
  vpc_cidr                   = var.vpc_cidr
  availability_zones         = var.availability_zones
  nat_gateway_count          = 1
  enable_interface_endpoints = false
  log_retention_days         = 14
  elb_account_id             = var.elb_account_id

  rds_instance_class        = "db.t4g.micro"
  rds_allocated_storage     = 20
  rds_max_allocated_storage = 50
  rds_multi_az              = false
  rds_backup_retention_days = 7

  redis_node_type          = "cache.t4g.micro"
  redis_num_cache_clusters = 1

  create_oidc_provider       = var.create_oidc_provider
  existing_oidc_provider_arn = var.existing_oidc_provider_arn
  github_repository          = var.github_repository
  github_environment_name    = "development"
  tfstate_bucket_name        = var.tfstate_bucket_name

  route53_zone_id = var.route53_zone_id
  api_domain_name = var.api_domain_name

  laravel_api_cpu           = "512"
  laravel_api_memory        = "1024"
  laravel_api_desired_count = 1
  laravel_api_max_count     = 3
  python_ai_cpu             = "512"
  python_ai_memory          = "1024"
  python_ai_desired_count   = 1
  worker_cpu                = "256"
  worker_memory             = "512"
  worker_desired_count      = 1
  monthly_budget_usd        = 150
}
