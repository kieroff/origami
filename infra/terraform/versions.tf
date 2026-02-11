# ─────────────────────────────────────────────────────────────
# Harpia ERP — Terraform Versions & Required Providers
# ─────────────────────────────────────────────────────────────
# Multi-cloud: AWS como provider padrão, interfaces abstraídas
# para facilitar migração para Azure/GCP.
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    # ── AWS (provider padrão) ──
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }

    # ── Kubernetes (provider-agnostic — funciona com EKS/AKS/GKE) ──
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.35"
    }

    # ── Helm (provider-agnostic — deploy de charts em qualquer K8s) ──
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.17"
    }

    # ── TLS (geração de certs para service mesh e mTLS) ──
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }

    # ── Random (geração de senhas e sufixos) ──
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }

    # ── kubectl (aplicar manifests K8s raw — ArgoCD, CRDs) ──
    kubectl = {
      source  = "alekc/kubectl"
      version = "~> 2.1"
    }
  }
}
