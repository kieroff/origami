# ─────────────────────────────────────────────────────────────
# Harpia ERP — Variáveis Globais
# ─────────────────────────────────────────────────────────────

# ── Projeto ──────────────────────────────────────────────────

variable "project_name" {
  description = "Nome do projeto (usado como prefixo em todos os recursos)"
  type        = string
  default     = "harpia"
}

variable "environment" {
  description = "Ambiente de deploy (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser 'dev', 'staging' ou 'prod'."
  }
}

# ── Cloud Provider ───────────────────────────────────────────

variable "cloud_provider" {
  description = "Cloud provider ativo (aws, azure, gcp). Módulos usam isso para selecionar implementação."
  type        = string
  default     = "aws"
  validation {
    condition     = contains(["aws", "azure", "gcp"], var.cloud_provider)
    error_message = "cloud_provider deve ser 'aws', 'azure' ou 'gcp'."
  }
}

variable "region" {
  description = "Região principal de deploy"
  type        = string
  default     = "sa-east-1"
}

variable "secondary_region" {
  description = "Região secundária para DR (opcional)"
  type        = string
  default     = ""
}

# ── Rede ─────────────────────────────────────────────────────

variable "vpc_cidr" {
  description = "CIDR block para VPC principal"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Lista de AZs a utilizar"
  type        = list(string)
  default     = ["sa-east-1a", "sa-east-1b", "sa-east-1c"]
}

# ── Kubernetes ───────────────────────────────────────────────

variable "kubernetes_version" {
  description = "Versão do Kubernetes (EKS/AKS/GKE)"
  type        = string
  default     = "1.31"
}

variable "node_instance_types" {
  description = "Tipos de instância para node group principal"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_min_size" {
  description = "Mínimo de nós no node group"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Máximo de nós no node group"
  type        = number
  default     = 6
}

variable "node_desired_size" {
  description = "Quantidade desejada de nós"
  type        = number
  default     = 2
}

# ── Banco de Dados ───────────────────────────────────────────

variable "postgres_version" {
  description = "Versão do PostgreSQL"
  type        = string
  default     = "16"
}

variable "postgres_instance_class" {
  description = "Classe da instância do PostgreSQL (RDS/Cloud SQL/Azure DB)"
  type        = string
  default     = "db.t3.medium"
}

variable "postgres_allocated_storage" {
  description = "Storage alocado em GB"
  type        = number
  default     = 20
}

variable "postgres_multi_az" {
  description = "Habilitar Multi-AZ para alta disponibilidade"
  type        = bool
  default     = false
}

variable "postgres_databases" {
  description = "Lista de databases a criar no cluster PostgreSQL"
  type        = list(string)
  default     = ["harpia_api", "harpia_auth"]
}

# ── Redis ────────────────────────────────────────────────────

variable "redis_version" {
  description = "Versão do Redis (engine version)"
  type        = string
  default     = "7.1"
}

variable "redis_node_type" {
  description = "Tipo de nó do Redis (ElastiCache/Memorystore/Azure Cache)"
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_num_cache_nodes" {
  description = "Número de nós do cluster Redis"
  type        = number
  default     = 1
}

# ── Storage (S3/Blob/GCS) ────────────────────────────────────

variable "storage_buckets" {
  description = "Buckets de object storage a criar"
  type = map(object({
    versioning = bool
    lifecycle_days = number
  }))
  default = {
    files = {
      versioning     = true
      lifecycle_days = 90
    }
    backups = {
      versioning     = true
      lifecycle_days = 365
    }
  }
}

# ── DNS ──────────────────────────────────────────────────────

variable "domain_name" {
  description = "Domínio principal da aplicação"
  type        = string
  default     = "harpia.app"
}

variable "auth_domain_name" {
  description = "Domínio do auth server"
  type        = string
  default     = "auth.harpia.cloud"
}

variable "create_dns_zone" {
  description = "Se true, cria a hosted zone DNS. Se false, usa zona existente."
  type        = bool
  default     = true
}

# ── Observability ────────────────────────────────────────────

variable "enable_monitoring" {
  description = "Habilitar stack de monitoramento (Prometheus, Grafana, OTEL)"
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Habilitar instalação de ArgoCD via Helm"
  type        = bool
  default     = true
}

variable "grafana_admin_password" {
  description = "Senha admin do Grafana"
  type        = string
  sensitive   = true
  default     = ""
}

# ── Tags ─────────────────────────────────────────────────────

variable "extra_tags" {
  description = "Tags extras a aplicar em todos os recursos"
  type        = map(string)
  default     = {}
}
