variable "name_prefix" {
  type = string
}

variable "is_production" {
  type    = bool
  default = false
}

variable "nats_chart_version" {
  description = "Versão do Helm chart do NATS"
  type        = string
  default     = "1.2.6"
}

variable "nats_replicas" {
  description = "Número de réplicas do NATS"
  type        = number
  default     = 3
}

variable "nats_cluster_enabled" {
  description = "Habilitar clustering do NATS"
  type        = bool
  default     = true
}

variable "nats_jetstream_enabled" {
  description = "Habilitar JetStream (persistência de mensagens)"
  type        = bool
  default     = true
}

variable "nats_jetstream_mem" {
  description = "Memória máxima para JetStream memory store"
  type        = string
  default     = "256Mi"
}

variable "nats_jetstream_file" {
  description = "Storage máximo para JetStream file store"
  type        = string
  default     = "1Gi"
}
