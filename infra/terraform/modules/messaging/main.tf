# ─────────────────────────────────────────────────────────────
# Módulo: Messaging (NATS via Helm)
# Provider-agnostic — usa Helm chart no cluster K8s
# ─────────────────────────────────────────────────────────────

resource "kubernetes_namespace" "nats" {
  metadata {
    name = "nats"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "app.kubernetes.io/part-of"    = var.name_prefix
    }
  }
}

resource "helm_release" "nats" {
  name       = "nats"
  namespace  = kubernetes_namespace.nats.metadata[0].name
  repository = "https://nats-io.github.io/k8s/helm/charts/"
  chart      = "nats"
  version    = var.nats_chart_version

  values = [yamlencode({
    config = {
      cluster = {
        enabled  = var.nats_cluster_enabled
        replicas = var.nats_replicas
      }
      jetstream = {
        enabled = var.nats_jetstream_enabled
        memoryStore = {
          maxSize = var.nats_jetstream_mem
        }
        fileStore = {
          maxSize = var.nats_jetstream_file
          storageDirectory = "/data/jetstream"
        }
      }
      monitor = {
        enabled = true
        port    = 8222
      }
    }
    container = {
      merge = {
        resources = {
          requests = {
            cpu    = var.is_production ? "500m" : "100m"
            memory = var.is_production ? "512Mi" : "128Mi"
          }
          limits = {
            cpu    = var.is_production ? "1000m" : "250m"
            memory = var.is_production ? "1Gi" : "256Mi"
          }
        }
      }
    }
    podTemplate = {
      merge = {
        metadata = {
          labels = {
            "app.kubernetes.io/part-of" = var.name_prefix
          }
        }
      }
    }
  })]

  set {
    name  = "fullnameOverride"
    value = "nats"
  }

  wait    = true
  timeout = 300

  depends_on = [kubernetes_namespace.nats]
}
