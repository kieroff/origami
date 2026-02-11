output "nginx_ingress_namespace" {
  value = kubernetes_namespace.ingress_nginx.metadata[0].name
}

output "monitoring_namespace" {
  value = var.enable_monitoring ? kubernetes_namespace.monitoring[0].metadata[0].name : ""
}

output "argocd_namespace" {
  value = var.enable_argocd ? kubernetes_namespace.argocd[0].metadata[0].name : ""
}

output "cert_manager_namespace" {
  value = kubernetes_namespace.cert_manager.metadata[0].name
}

output "external_secrets_namespace" {
  value = kubernetes_namespace.external_secrets.metadata[0].name
}
