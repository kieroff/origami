variable "domain_name" {
  type = string
}

variable "auth_domain_name" {
  type    = string
  default = ""
}

variable "create_zone" {
  description = "Criar nova hosted zone? (false = usar existente)"
  type        = bool
  default     = true
}

variable "create_auth_zone" {
  type    = bool
  default = false
}

variable "lb_dns_name" {
  description = "DNS name do Load Balancer (vazio = não criar records)"
  type        = string
  default     = ""
}

variable "lb_zone_id" {
  description = "Zone ID do Load Balancer (para alias record)"
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
