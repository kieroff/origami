# ─────────────────────────────────────────────────────────────
# Harpia ERP — Root Module (composição de todos os módulos)
# ─────────────────────────────────────────────────────────────
# Este é o módulo raiz chamado pelos envs/*/main.tf.
# Ele orquestra todos os módulos na ordem correta.
# ─────────────────────────────────────────────────────────────

# ── Provider Configuration (passado pelo env caller) ─────────

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ══════════════════════════════════════════════════════════════
# 1. NETWORK — VPC, Subnets, Security Groups
# ══════════════════════════════════════════════════════════════

module "network" {
  source = "./modules/network"

  name_prefix         = local.name_prefix
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  public_subnet_cidrs   = local.public_subnet_cidrs
  private_subnet_cidrs  = local.private_subnet_cidrs
  database_subnet_cidrs = local.database_subnet_cidrs
  enable_nat_gateway    = true

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 2. KUBERNETES — EKS Cluster & Node Groups
# ══════════════════════════════════════════════════════════════

module "kubernetes" {
  source = "./modules/kubernetes"

  name_prefix               = local.name_prefix
  environment               = var.environment
  kubernetes_version        = var.kubernetes_version
  private_subnet_ids        = module.network.private_subnet_ids
  public_subnet_ids         = module.network.public_subnet_ids
  cluster_security_group_id = module.network.eks_cluster_security_group_id
  node_security_group_id    = module.network.eks_nodes_security_group_id
  node_instance_types       = var.node_instance_types
  node_desired_size         = var.node_desired_size
  node_min_size             = var.node_min_size
  node_max_size             = var.node_max_size
  use_spot_instances        = local.is_dev
  enable_public_access      = !local.is_production
  enable_cluster_logging    = true

  tags = local.common_tags
}

# ── Kubernetes & Helm providers (dependem do cluster) ────────

provider "kubernetes" {
  host                   = module.kubernetes.cluster_endpoint
  cluster_ca_certificate = base64decode(module.kubernetes.cluster_certificate_authority)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.kubernetes.cluster_name]
  }
}

provider "helm" {
  kubernetes {
    host                   = module.kubernetes.cluster_endpoint
    cluster_ca_certificate = base64decode(module.kubernetes.cluster_certificate_authority)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.kubernetes.cluster_name]
    }
  }
}

provider "kubectl" {
  host                   = module.kubernetes.cluster_endpoint
  cluster_ca_certificate = base64decode(module.kubernetes.cluster_certificate_authority)
  load_config_file       = false
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.kubernetes.cluster_name]
  }
}

# ══════════════════════════════════════════════════════════════
# 3. DATABASES — PostgreSQL (RDS) + Redis (ElastiCache)
# ══════════════════════════════════════════════════════════════

module "databases" {
  source = "./modules/databases"

  name_prefix                   = local.name_prefix
  is_production                 = local.is_production
  postgres_version              = var.postgres_version
  postgres_instance_class       = var.postgres_instance_class
  postgres_allocated_storage    = var.postgres_allocated_storage
  postgres_multi_az             = var.postgres_multi_az
  redis_version                 = var.redis_version
  redis_node_type               = var.redis_node_type
  redis_num_cache_nodes         = var.redis_num_cache_nodes
  db_subnet_group_name          = module.network.db_subnet_group_name
  elasticache_subnet_group_name = module.network.elasticache_subnet_group_name
  database_security_group_id    = module.network.database_security_group_id

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 4. STORAGE — S3 Buckets
# ══════════════════════════════════════════════════════════════

module "storage" {
  source = "./modules/storage"

  name_prefix = local.name_prefix
  buckets     = var.storage_buckets
  kms_key_arn = module.security.kms_key_arn

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 5. REGISTRY — ECR Container Registry
# ══════════════════════════════════════════════════════════════

module "registry" {
  source = "./modules/registry"

  name_prefix = local.name_prefix

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 6. DNS — Route53 + ACM Certificates
# ══════════════════════════════════════════════════════════════

module "dns" {
  source = "./modules/dns"

  domain_name      = var.domain_name
  auth_domain_name = var.auth_domain_name
  create_zone      = var.create_dns_zone

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 7. SECURITY — IAM, KMS, IRSA
# ══════════════════════════════════════════════════════════════

module "security" {
  source = "./modules/security"

  name_prefix          = local.name_prefix
  is_production        = local.is_production
  oidc_provider_arn    = module.kubernetes.oidc_provider_arn
  oidc_issuer_url      = module.kubernetes.cluster_oidc_issuer_url
  s3_access_policy_arn = module.storage.s3_access_policy_arn

  tags = local.common_tags
}

# ══════════════════════════════════════════════════════════════
# 8. MESSAGING — NATS (via Helm)
# ══════════════════════════════════════════════════════════════

module "messaging" {
  source = "./modules/messaging"

  name_prefix          = local.name_prefix
  is_production        = local.is_production
  nats_replicas        = local.is_production ? 3 : 1
  nats_cluster_enabled = local.is_production
  nats_jetstream_enabled = true
  nats_jetstream_mem   = local.is_production ? "1Gi" : "256Mi"
  nats_jetstream_file  = local.is_production ? "10Gi" : "1Gi"

  depends_on = [module.kubernetes]
}

# ══════════════════════════════════════════════════════════════
# 9. OBSERVABILITY — Prometheus, Grafana, OTEL, ArgoCD, etc.
# ══════════════════════════════════════════════════════════════

module "observability" {
  source = "./modules/observability"

  name_prefix            = local.name_prefix
  is_production          = local.is_production
  region                 = var.region
  domain_name            = var.domain_name
  enable_monitoring      = var.enable_monitoring
  enable_argocd          = var.enable_argocd
  acm_certificate_arn    = module.dns.certificate_validated_arn
  eso_role_arn           = module.security.eso_role_arn
  grafana_admin_password = var.grafana_admin_password

  depends_on = [module.kubernetes]
}

# ── Namespace da aplicação Harpia ────────────────────────────

resource "kubernetes_namespace" "harpia" {
  metadata {
    name = "harpia"
    labels = {
      "app.kubernetes.io/part-of"    = "harpia-erp"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  depends_on = [module.kubernetes]
}
