# ─────────────────────────────────────────────────────────────
# Harpia ERP — Environment: PROD
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.7.0"

  backend "s3" {
    bucket         = "harpia-terraform-state"
    key            = "prod/terraform.tfstate"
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
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

module "harpia" {
  source = "../../"

  project_name   = "harpia"
  environment    = "prod"
  cloud_provider = "aws"
  region         = "sa-east-1"

  # ── Rede ──
  vpc_cidr           = "10.2.0.0/16"
  availability_zones = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]

  # ── Kubernetes (prod = robusto) ──
  kubernetes_version  = "1.31"
  node_instance_types = ["t3.xlarge", "t3.large"]
  node_min_size       = 3
  node_max_size       = 10
  node_desired_size   = 3

  # ── PostgreSQL (prod = HA) ──
  postgres_version          = "16"
  postgres_instance_class   = "db.r6g.large"
  postgres_allocated_storage = 100
  postgres_multi_az         = true

  # ── Redis (prod = replicado) ──
  redis_version         = "7.1"
  redis_node_type       = "cache.r6g.large"
  redis_num_cache_nodes = 2

  # ── Storage ──
  storage_buckets = {
    files = {
      versioning     = true
      lifecycle_days = 365
    }
    backups = {
      versioning     = true
      lifecycle_days = 730
    }
  }

  # ── DNS ──
  domain_name      = "harpia.app"
  auth_domain_name = "auth.harpia.cloud"
  create_dns_zone  = true

  # ── Observability ──
  enable_monitoring      = true
  enable_argocd          = true
  grafana_admin_password = var.grafana_admin_password

  extra_tags = {
    CostCenter  = "production"
    Compliance  = "lgpd"
  }
}

variable "region" {
  default = "sa-east-1"
}

variable "grafana_admin_password" {
  type      = string
  sensitive = true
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

output "nameservers" {
  description = "Configurar estes nameservers no registrar do domínio"
  value       = module.harpia.nameservers
}
