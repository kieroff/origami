# ─────────────────────────────────────────────────────────────
# Harpia ERP — Environment: DEV
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.7.0"

  backend "s3" {
    bucket         = "harpia-terraform-state"
    key            = "dev/terraform.tfstate"
    region         = "sa-east-1"
    encrypt        = true
    dynamodb_table = "harpia-terraform-locks"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "harpia"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

module "harpia" {
  source = "../../"

  # ── Projeto ──
  project_name   = "harpia"
  environment    = "dev"
  cloud_provider = "aws"
  region         = "sa-east-1"

  # ── Rede ──
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["sa-east-1a", "sa-east-1b"]

  # ── Kubernetes (sizing leve) ──
  kubernetes_version  = "1.31"
  node_instance_types = ["t3.medium"]
  node_min_size       = 1
  node_max_size       = 3
  node_desired_size   = 2

  # ── PostgreSQL (dev = menor possível) ──
  postgres_version          = "16"
  postgres_instance_class   = "db.t3.micro"
  postgres_allocated_storage = 20
  postgres_multi_az         = false

  # ── Redis (dev = single node) ──
  redis_version         = "7.1"
  redis_node_type       = "cache.t3.micro"
  redis_num_cache_nodes = 1

  # ── Storage ──
  storage_buckets = {
    files = {
      versioning     = false
      lifecycle_days = 30
    }
    backups = {
      versioning     = true
      lifecycle_days = 90
    }
  }

  # ── DNS ──
  domain_name     = "harpia.app"
  auth_domain_name = "auth.harpia.cloud"
  create_dns_zone = true

  # ── Observability ──
  enable_monitoring = true
  enable_argocd     = true

  extra_tags = {
    CostCenter = "development"
  }
}

output "kubeconfig_command" {
  value = module.harpia.kubernetes_kubeconfig_command
}

output "postgres_endpoint" {
  value     = module.harpia.postgres_endpoint
  sensitive = true
}

output "redis_endpoint" {
  value     = module.harpia.redis_endpoint
  sensitive = true
}
