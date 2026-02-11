# ─────────────────────────────────────────────────────────────
# Módulo: Databases — Outputs
# ─────────────────────────────────────────────────────────────

output "postgres_endpoint" {
  description = "Endpoint do PostgreSQL"
  value       = aws_db_instance.postgres.endpoint
}

output "postgres_address" {
  description = "Hostname do PostgreSQL (sem porta)"
  value       = aws_db_instance.postgres.address
}

output "postgres_port" {
  description = "Porta do PostgreSQL"
  value       = aws_db_instance.postgres.port
}

output "postgres_database_name" {
  description = "Nome do database padrão"
  value       = aws_db_instance.postgres.db_name
}

output "postgres_username" {
  description = "Usuário master"
  value       = aws_db_instance.postgres.username
  sensitive   = true
}

output "postgres_password" {
  description = "Senha master"
  value       = random_password.postgres.result
  sensitive   = true
}

output "redis_endpoint" {
  description = "Endpoint primário do Redis"
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "redis_port" {
  description = "Porta do Redis"
  value       = 6379
}

output "redis_auth_token" {
  description = "Token de autenticação do Redis"
  value       = random_password.redis.result
  sensitive   = true
}

output "postgres_url_ssm_arn" {
  description = "ARN do SSM parameter com a URL do PostgreSQL"
  value       = aws_ssm_parameter.postgres_url.arn
}

output "redis_url_ssm_arn" {
  description = "ARN do SSM parameter com a URL do Redis"
  value       = aws_ssm_parameter.redis_url.arn
}
