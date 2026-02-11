# ─────────────────────────────────────────────────────────────
# Módulo: Network — Variables
# ─────────────────────────────────────────────────────────────

variable "name_prefix" {
  description = "Prefixo para nomes de recursos"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block da VPC"
  type        = string
}

variable "availability_zones" {
  description = "Lista de AZs"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDRs das subnets públicas"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDRs das subnets privadas"
  type        = list(string)
}

variable "database_subnet_cidrs" {
  description = "CIDRs das subnets de database"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Habilitar NAT Gateway para acesso à internet a partir de subnets privadas"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags padrão"
  type        = map(string)
  default     = {}
}
