variable "name_prefix" {
  type = string
}

variable "is_production" {
  type    = bool
  default = false
}

variable "region" {
  type = string
}

variable "domain_name" {
  type = string
}

# ── Feature toggles ──────────────────────────────────────────

variable "enable_monitoring" {
  type    = bool
  default = true
}

variable "enable_argocd" {
  type    = bool
  default = true
}

# ── TLS / Certificates ──────────────────────────────────────

variable "acm_certificate_arn" {
  description = "ARN do certificado ACM (para NGINX Ingress NLB)"
  type        = string
  default     = ""
}

variable "letsencrypt_email" {
  description = "Email para Let's Encrypt"
  type        = string
  default     = "devops@harpia.app"
}

# ── External Secrets ─────────────────────────────────────────

variable "eso_role_arn" {
  description = "ARN da IAM role para External Secrets Operator (IRSA)"
  type        = string
}

# ── Grafana ──────────────────────────────────────────────────

variable "grafana_admin_password" {
  type      = string
  default   = ""
  sensitive = true
}

# ── ArgoCD ───────────────────────────────────────────────────

variable "argocd_repo_url" {
  description = "URL do repositório Git do projeto"
  type        = string
  default     = "https://github.com/harpia-erp/codex.git"
}

# ── Chart Versions ───────────────────────────────────────────

variable "nginx_ingress_version" {
  type    = string
  default = "4.12.0"
}

variable "cert_manager_version" {
  type    = string
  default = "1.16.3"
}

variable "external_secrets_version" {
  type    = string
  default = "0.12.1"
}

variable "prometheus_stack_version" {
  type    = string
  default = "67.9.0"
}

variable "otel_collector_version" {
  type    = string
  default = "0.108.0"
}

variable "argocd_version" {
  type    = string
  default = "7.7.12"
}
