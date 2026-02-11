output "kms_key_arn" {
  description = "ARN da chave KMS"
  value       = aws_kms_key.main.arn
}

output "kms_key_id" {
  description = "ID da chave KMS"
  value       = aws_kms_key.main.key_id
}

output "app_pods_role_arn" {
  description = "ARN da IAM role para pods da aplicação (IRSA)"
  value       = aws_iam_role.app_pods.arn
}

output "eso_role_arn" {
  description = "ARN da IAM role para External Secrets Operator"
  value       = aws_iam_role.eso.arn
}
