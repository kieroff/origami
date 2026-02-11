output "zone_id" {
  description = "ID da hosted zone principal"
  value       = local.zone_id
}

output "nameservers" {
  description = "Nameservers da zona (configurar no registrar)"
  value       = var.create_zone ? aws_route53_zone.main[0].name_servers : []
}

output "certificate_arn" {
  description = "ARN do certificado ACM"
  value       = aws_acm_certificate.main.arn
}

output "certificate_validated_arn" {
  description = "ARN do certificado ACM (após validação)"
  value       = aws_acm_certificate_validation.main.certificate_arn
}
