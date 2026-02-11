# ─────────────────────────────────────────────────────────────
# Módulo: Databases — Variables
# ─────────────────────────────────────────────────────────────

variable "name_prefix" {
  type = string
}

variable "is_production" {
  type    = bool
  default = false
}

# ── PostgreSQL ───────────────────────────────────────────────

variable "postgres_version" {
  type    = string
  default = "16"
}

variable "postgres_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "postgres_allocated_storage" {
  type    = number
  default = 20
}

variable "postgres_multi_az" {
  type    = bool
  default = false
}

variable "postgres_default_db" {
  description = "Nome do database padrão"
  type        = string
  default     = "harpia"
}

variable "postgres_username" {
  description = "Usuário master do PostgreSQL"
  type        = string
  default     = "harpia_admin"
}

# ── Redis ────────────────────────────────────────────────────

variable "redis_version" {
  type    = string
  default = "7.1"
}

variable "redis_node_type" {
  type    = string
  default = "cache.t3.micro"
}

variable "redis_num_cache_nodes" {
  type    = number
  default = 1
}

# ── Network ──────────────────────────────────────────────────

variable "db_subnet_group_name" {
  type = string
}

variable "elasticache_subnet_group_name" {
  type = string
}

variable "database_security_group_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
