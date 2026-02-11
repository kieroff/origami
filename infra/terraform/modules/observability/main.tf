# ─────────────────────────────────────────────────────────────
# Módulo: Observability & Platform (Helm charts)
# Provider-agnostic — tudo instalado via Helm no cluster K8s
# Inclui: Prometheus, Grafana, OTEL, ArgoCD, NGINX Ingress,
#         cert-manager, External Secrets Operator
# ─────────────────────────────────────────────────────────────

# ── Namespaces ───────────────────────────────────────────────

resource "kubernetes_namespace" "monitoring" {
  count = var.enable_monitoring ? 1 : 0
  metadata {
    name = "monitoring"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "kubernetes_namespace" "argocd" {
  count = var.enable_argocd ? 1 : 0
  metadata {
    name = "argocd"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "kubernetes_namespace" "ingress_nginx" {
  metadata {
    name = "ingress-nginx"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "kubernetes_namespace" "cert_manager" {
  metadata {
    name = "cert-manager"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "kubernetes_namespace" "external_secrets" {
  metadata {
    name = "external-secrets"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

# ══════════════════════════════════════════════════════════════
# NGINX Ingress Controller
# ══════════════════════════════════════════════════════════════

resource "helm_release" "nginx_ingress" {
  name       = "ingress-nginx"
  namespace  = kubernetes_namespace.ingress_nginx.metadata[0].name
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = var.nginx_ingress_version

  values = [yamlencode({
    controller = {
      replicaCount = var.is_production ? 2 : 1
      service = {
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-type"            = "nlb"
          "service.beta.kubernetes.io/aws-load-balancer-scheme"          = "internet-facing"
          "service.beta.kubernetes.io/aws-load-balancer-ssl-cert"        = var.acm_certificate_arn
          "service.beta.kubernetes.io/aws-load-balancer-ssl-ports"       = "443"
          "service.beta.kubernetes.io/aws-load-balancer-backend-protocol" = "tcp"
        }
      }
      metrics = {
        enabled = true
        serviceMonitor = {
          enabled = var.enable_monitoring
        }
      }
      config = {
        "use-forwarded-headers" = "true"
        "compute-full-forwarded-for" = "true"
        "use-proxy-protocol" = "false"
      }
    }
  })]

  wait    = true
  timeout = 300
}

# ══════════════════════════════════════════════════════════════
# cert-manager (TLS automático com Let's Encrypt)
# ══════════════════════════════════════════════════════════════

resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  namespace  = kubernetes_namespace.cert_manager.metadata[0].name
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  version    = var.cert_manager_version

  set {
    name  = "crds.enabled"
    value = "true"
  }

  set {
    name  = "prometheus.enabled"
    value = tostring(var.enable_monitoring)
  }

  wait    = true
  timeout = 300
}

# ClusterIssuer para Let's Encrypt
resource "kubectl_manifest" "letsencrypt_prod" {
  yaml_body = yamlencode({
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata = {
      name = "letsencrypt-prod"
    }
    spec = {
      acme = {
        server = "https://acme-v02.api.letsencrypt.org/directory"
        email  = var.letsencrypt_email
        privateKeySecretRef = {
          name = "letsencrypt-prod-key"
        }
        solvers = [{
          http01 = {
            ingress = {
              class = "nginx"
            }
          }
        }]
      }
    }
  })

  depends_on = [helm_release.cert_manager]
}

# ══════════════════════════════════════════════════════════════
# External Secrets Operator
# ══════════════════════════════════════════════════════════════

resource "helm_release" "external_secrets" {
  name       = "external-secrets"
  namespace  = kubernetes_namespace.external_secrets.metadata[0].name
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = var.external_secrets_version

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = var.eso_role_arn
  }

  wait    = true
  timeout = 300
}

# ClusterSecretStore apontando para AWS SSM
resource "kubectl_manifest" "cluster_secret_store" {
  yaml_body = yamlencode({
    apiVersion = "external-secrets.io/v1beta1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "aws-ssm"
    }
    spec = {
      provider = {
        aws = {
          service = "ParameterStore"
          region  = var.region
          auth = {
            jwt = {
              serviceAccountRef = {
                name      = "external-secrets"
                namespace = "external-secrets"
              }
            }
          }
        }
      }
    }
  })

  depends_on = [helm_release.external_secrets]
}

# ══════════════════════════════════════════════════════════════
# Prometheus + Grafana (kube-prometheus-stack)
# ══════════════════════════════════════════════════════════════

resource "helm_release" "kube_prometheus" {
  count      = var.enable_monitoring ? 1 : 0
  name       = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.monitoring[0].metadata[0].name
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = var.prometheus_stack_version

  values = [yamlencode({
    prometheus = {
      prometheusSpec = {
        retention = var.is_production ? "30d" : "7d"
        resources = {
          requests = {
            cpu    = var.is_production ? "500m" : "100m"
            memory = var.is_production ? "2Gi" : "512Mi"
          }
        }
        serviceMonitorSelectorNilUsesHelmValues = false
        podMonitorSelectorNilUsesHelmValues     = false
        storageSpec = {
          volumeClaimTemplate = {
            spec = {
              accessModes = ["ReadWriteOnce"]
              resources = {
                requests = {
                  storage = var.is_production ? "50Gi" : "10Gi"
                }
              }
            }
          }
        }
      }
    }
    grafana = {
      adminPassword = var.grafana_admin_password != "" ? var.grafana_admin_password : null
      persistence = {
        enabled = true
        size    = "5Gi"
      }
      dashboardProviders = {
        "dashboardproviders.yaml" = {
          apiVersion = 1
          providers = [{
            name      = "harpia"
            orgId     = 1
            folder    = "Harpia ERP"
            type      = "file"
            disableDeletion = false
            editable  = true
            options = {
              path = "/var/lib/grafana/dashboards/harpia"
            }
          }]
        }
      }
    }
    alertmanager = {
      enabled = var.is_production
    }
  })]

  wait    = true
  timeout = 600
}

# ══════════════════════════════════════════════════════════════
# OpenTelemetry Collector
# ══════════════════════════════════════════════════════════════

resource "helm_release" "otel_collector" {
  count      = var.enable_monitoring ? 1 : 0
  name       = "otel-collector"
  namespace  = kubernetes_namespace.monitoring[0].metadata[0].name
  repository = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart      = "opentelemetry-collector"
  version    = var.otel_collector_version

  values = [yamlencode({
    mode = "deployment"
    config = {
      receivers = {
        otlp = {
          protocols = {
            grpc = { endpoint = "0.0.0.0:4317" }
            http = { endpoint = "0.0.0.0:4318" }
          }
        }
      }
      processors = {
        batch     = {}
        memory_limiter = {
          check_interval  = "5s"
          limit_mib       = 512
          spike_limit_mib = 128
        }
      }
      exporters = {
        prometheus = {
          endpoint = "0.0.0.0:8889"
        }
        logging = {
          loglevel = var.is_production ? "warn" : "info"
        }
      }
      service = {
        pipelines = {
          traces = {
            receivers  = ["otlp"]
            processors = ["memory_limiter", "batch"]
            exporters  = ["logging"]
          }
          metrics = {
            receivers  = ["otlp"]
            processors = ["memory_limiter", "batch"]
            exporters  = ["prometheus", "logging"]
          }
        }
      }
    }
    service = {
      type = "ClusterIP"
    }
    ports = {
      otlp-grpc = { containerPort = 4317 }
      otlp-http = { containerPort = 4318 }
      metrics   = { containerPort = 8889 }
    }
  })]

  wait    = true
  timeout = 300
}

# ══════════════════════════════════════════════════════════════
# ArgoCD
# ══════════════════════════════════════════════════════════════

resource "helm_release" "argocd" {
  count      = var.enable_argocd ? 1 : 0
  name       = "argocd"
  namespace  = kubernetes_namespace.argocd[0].metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.argocd_version

  values = [yamlencode({
    global = {
      domain = "argocd.${var.domain_name}"
    }
    configs = {
      params = {
        "server.insecure" = !var.is_production
      }
      repositories = {
        "harpia-erp" = {
          url  = var.argocd_repo_url
          type = "git"
        }
      }
    }
    server = {
      replicas = var.is_production ? 2 : 1
      ingress = {
        enabled          = true
        ingressClassName = "nginx"
        annotations = {
          "cert-manager.io/cluster-issuer" = "letsencrypt-prod"
        }
        tls = true
      }
    }
    controller = {
      replicas = 1
    }
    repoServer = {
      replicas = var.is_production ? 2 : 1
    }
    applicationSet = {
      replicas = 1
    }
  })]

  wait    = true
  timeout = 600

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
  ]
}
