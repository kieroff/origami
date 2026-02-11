output "nats_url" {
  description = "URL interna do NATS (para services se conectarem)"
  value       = "nats://nats.nats.svc.cluster.local:4222"
}

output "nats_namespace" {
  description = "Namespace do NATS"
  value       = kubernetes_namespace.nats.metadata[0].name
}
