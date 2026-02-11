# ─────────────────────────────────────────────────────────────
# Módulo: Kubernetes — Variables
# ─────────────────────────────────────────────────────────────

variable "name_prefix" {
  description = "Prefixo para nomes de recursos"
  type        = string
}

variable "environment" {
  description = "Ambiente (dev, staging, prod)"
  type        = string
}

variable "kubernetes_version" {
  description = "Versão do Kubernetes"
  type        = string
  default     = "1.31"
}

variable "private_subnet_ids" {
  description = "IDs das subnets privadas para nodes"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "IDs das subnets públicas para LB"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "Security group ID do cluster"
  type        = string
}

variable "node_security_group_id" {
  description = "Security group ID dos nodes"
  type        = string
}

variable "node_instance_types" {
  description = "Tipos de instância"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 6
}

variable "use_spot_instances" {
  description = "Usar instâncias spot para economizar (dev/staging)"
  type        = bool
  default     = false
}

variable "enable_public_access" {
  description = "Habilitar acesso público ao endpoint da API do cluster"
  type        = bool
  default     = true
}

variable "enable_cluster_logging" {
  description = "Habilitar logging do control plane para CloudWatch"
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
