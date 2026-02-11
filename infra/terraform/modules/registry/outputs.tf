data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

output "registry_url" {
  description = "URL base do ECR"
  value       = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${data.aws_region.current.name}.amazonaws.com"
}

output "repository_urls" {
  description = "URLs dos repositórios individuais"
  value       = { for k, v in aws_ecr_repository.repos : k => v.repository_url }
}
