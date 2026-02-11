# ─────────────────────────────────────────────────────────────
# Harpia ERP — Locals (tags, naming, computed)
# ─────────────────────────────────────────────────────────────

locals {
  # ── Naming Convention ──
  name_prefix = "${var.project_name}-${var.environment}"

  # ── Tags Padrão (aplicadas a TODOS os recursos) ──
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Repository  = "harpia-erp/codex"
    },
    var.extra_tags
  )

  # ── Subnet CIDRs (calculados a partir do VPC CIDR) ──
  # Public subnets:  10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24
  # Private subnets: 10.0.11.0/24, 10.0.12.0/24, 10.0.13.0/24
  # Database subnets: 10.0.21.0/24, 10.0.22.0/24, 10.0.23.0/24
  public_subnet_cidrs   = [for i, az in var.availability_zones : cidrsubnet(var.vpc_cidr, 8, i + 1)]
  private_subnet_cidrs  = [for i, az in var.availability_zones : cidrsubnet(var.vpc_cidr, 8, i + 11)]
  database_subnet_cidrs = [for i, az in var.availability_zones : cidrsubnet(var.vpc_cidr, 8, i + 21)]

  # ── Container Images (referência centralizada) ──
  container_images = {
    api          = "ghcr.io/harpia/api"
    auth_server  = "ghcr.io/harpia/auth-server"
    bff_web      = "ghcr.io/harpia/bff-web"
    bff_pdv      = "ghcr.io/harpia/bff-pdv"
    bff_mobile   = "ghcr.io/harpia/bff-mobile"
    envoy_edge   = "ghcr.io/harpia/envoy-edge"
    ratelimit    = "ghcr.io/harpia/ratelimit"
  }

  # ── Feature flags por ambiente ──
  is_production = var.environment == "prod"
  is_staging    = var.environment == "staging"
  is_dev        = var.environment == "dev"

  # ── Sizing por ambiente ──
  sizing = {
    dev = {
      node_instance_types     = ["t3.medium"]
      node_desired            = 2
      node_min                = 1
      node_max                = 3
      postgres_instance_class = "db.t3.micro"
      postgres_storage        = 20
      postgres_multi_az       = false
      redis_node_type         = "cache.t3.micro"
      redis_nodes             = 1
    }
    staging = {
      node_instance_types     = ["t3.large"]
      node_desired            = 2
      node_min                = 2
      node_max                = 5
      postgres_instance_class = "db.t3.small"
      postgres_storage        = 50
      postgres_multi_az       = false
      redis_node_type         = "cache.t3.small"
      redis_nodes             = 1
    }
    prod = {
      node_instance_types     = ["t3.xlarge", "t3.large"]
      node_desired            = 3
      node_min                = 3
      node_max                = 10
      postgres_instance_class = "db.r6g.large"
      postgres_storage        = 100
      postgres_multi_az       = true
      redis_node_type         = "cache.r6g.large"
      redis_nodes             = 2
    }
  }

  env_sizing = local.sizing[var.environment]
}
