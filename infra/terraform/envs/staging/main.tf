# ─────────────────────────────────────────────────────────────
# Harpia ERP — Environment: STAGING
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.7.0"

  backend "s3" {
    bucket         = "harpia-terraform-state"
    key            = "staging/terraform.tfstate"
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
      Environment = "staging"
      ManagedBy   = "terraform"
    }
  }
}

module "harpia" {
  source = "../../"

  project_name   = "harpia"
  environment    = "staging"
  cloud_provider = "aws"
  region         = "sa-east-1"

  # ── Rede ──
  vpc_cidr           = "10.1.0.0/16"
  availability_zones = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]

  # ── Kubernetes (staging = intermediário) ──
  kubernetes_version  = "1.31"
  node_instance_types = ["t3.large"]
  node_min_size       = 2
  node_max_size       = 5
  node_desired_size   = 2

  # ── PostgreSQL ──
  postgres_version          = "16"
  postgres_instance_class   = "db.t3.small"
  postgres_allocated_storage = 50
  postgres_multi_az         = false

  # ── Redis ──
  redis_version         = "7.1"
  redis_node_type       = "cache.t3.small"
  redis_num_cache_nodes = 1

  # ── Storage ──
  storage_buckets = {
    files = {
      versioning     = true
      lifecycle_days = 60
    }
    backups = {
      versioning     = true
      lifecycle_days = 180
    }
  }

  # ── DNS ──
  domain_name      = "harpia.app"
  auth_domain_name = "auth.harpia.cloud"
  create_dns_zone  = false  # Usa zona criada pelo dev/prod

  # ── Observability ──
  enable_monitoring = true
  enable_argocd     = true

  extra_tags = {
    CostCenter = "staging"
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
