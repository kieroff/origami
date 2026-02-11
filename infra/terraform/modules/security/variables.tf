variable "name_prefix" {
  type = string
}

variable "is_production" {
  type    = bool
  default = false
}

variable "oidc_provider_arn" {
  description = "ARN do OIDC provider do EKS (para IRSA)"
  type        = string
}

variable "oidc_issuer_url" {
  description = "URL do OIDC issuer do EKS"
  type        = string
}

variable "s3_access_policy_arn" {
  description = "ARN da policy de acesso S3 (do módulo storage)"
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
