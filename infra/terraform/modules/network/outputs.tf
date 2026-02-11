# ─────────────────────────────────────────────────────────────
# Módulo: Network — Outputs
# ─────────────────────────────────────────────────────────────

output "vpc_id" {
  description = "ID da VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block da VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs das subnets públicas"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "IDs das subnets de database"
  value       = aws_subnet.database[*].id
}

output "eks_cluster_security_group_id" {
  description = "Security group ID do cluster EKS"
  value       = aws_security_group.eks_cluster.id
}

output "eks_nodes_security_group_id" {
  description = "Security group ID dos nodes EKS"
  value       = aws_security_group.eks_nodes.id
}

output "database_security_group_id" {
  description = "Security group ID dos databases"
  value       = aws_security_group.database.id
}

output "db_subnet_group_name" {
  description = "Nome do DB subnet group"
  value       = aws_db_subnet_group.main.name
}

output "elasticache_subnet_group_name" {
  description = "Nome do ElastiCache subnet group"
  value       = aws_elasticache_subnet_group.main.name
}

output "nat_gateway_ip" {
  description = "IP público do NAT Gateway"
  value       = var.enable_nat_gateway ? aws_eip.nat[0].public_ip : null
}
