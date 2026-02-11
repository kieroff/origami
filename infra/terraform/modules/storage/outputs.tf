output "bucket_names" {
  description = "Nomes dos buckets criados"
  value       = { for k, v in aws_s3_bucket.buckets : k => v.bucket }
}

output "bucket_arns" {
  description = "ARNs dos buckets"
  value       = { for k, v in aws_s3_bucket.buckets : k => v.arn }
}

output "s3_access_policy_arn" {
  description = "ARN da policy IAM para acesso S3"
  value       = aws_iam_policy.s3_access.arn
}
