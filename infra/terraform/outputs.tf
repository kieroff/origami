# ─────────────────────────────────────────────────────────────
# Harpia ERP — Outputs Globais
# ─────────────────────────────────────────────────────────────

# ── Network ──────────────────────────────────────────────────

output "vpc_id" {
  description = "ID da VPC"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas"
  value       = module.network.private_subnet_ids
}

# ── Kubernetes ───────────────────────────────────────────────

output "kubernetes_cluster_name" {
  description = "Nome do cluster Kubernetes"
  value       = module.kubernetes.cluster_name
}

output "kubernetes_cluster_endpoint" {
  description = "Endpoint da API do cluster"
  value       = module.kubernetes.cluster_endpoint
  sensitive   = true
}

output "kubernetes_kubeconfig_command" {
  description = "Comando para configurar kubectl"
  value       = module.kubernetes.kubeconfig_command
}

# ── Databases ────────────────────────────────────────────────

output "postgres_endpoint" {
  description = "Endpoint do PostgreSQL"
  value       = module.databases.postgres_endpoint
  sensitive   = true
}

output "redis_endpoint" {
  description = "Endpoint do Redis"
  value       = module.databases.redis_endpoint
  sensitive   = true
}

# ── Storage ──────────────────────────────────────────────────

output "storage_bucket_names" {
  description = "Nomes dos buckets de storage"
  value       = module.storage.bucket_names
}

# ── Registry ─────────────────────────────────────────────────

output "registry_url" {
  description = "URL do container registry"
  value       = module.registry.registry_url
}

# ── DNS ──────────────────────────────────────────────────────

output "nameservers" {
  description = "Nameservers da zona DNS (configurar no registrar)"
  value       = module.dns.nameservers
}
