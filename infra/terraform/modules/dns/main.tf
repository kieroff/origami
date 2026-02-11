# ─────────────────────────────────────────────────────────────
# Módulo: DNS (Route53)
# Provider: AWS Route53 (troque para azurerm_dns_zone /
#           google_dns_managed_zone para Azure/GCP)
# ─────────────────────────────────────────────────────────────

# ── Hosted Zone Principal ────────────────────────────────────

resource "aws_route53_zone" "main" {
  count = var.create_zone ? 1 : 0
  name  = var.domain_name

  tags = merge(var.tags, {
    Name = var.domain_name
  })
}

data "aws_route53_zone" "existing" {
  count = var.create_zone ? 0 : 1
  name  = var.domain_name
}

locals {
  zone_id = var.create_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id
}

# ── Hosted Zone Auth ─────────────────────────────────────────

resource "aws_route53_zone" "auth" {
  count = var.create_auth_zone ? 1 : 0
  name  = var.auth_domain_name

  tags = merge(var.tags, {
    Name = var.auth_domain_name
  })
}

# ── DNS Records ──────────────────────────────────────────────

# API — A record apontando para o Load Balancer
resource "aws_route53_record" "api" {
  count   = var.lb_dns_name != "" ? 1 : 0
  zone_id = local.zone_id
  name    = "api.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.lb_dns_name
    zone_id                = var.lb_zone_id
    evaluate_target_health = true
  }
}

# Wildcard — para BFFs e subdomínios futuros
resource "aws_route53_record" "wildcard" {
  count   = var.lb_dns_name != "" ? 1 : 0
  zone_id = local.zone_id
  name    = "*.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.lb_dns_name
    zone_id                = var.lb_zone_id
    evaluate_target_health = true
  }
}

# ── ACM Certificate (TLS automático) ────────────────────────

resource "aws_acm_certificate" "main" {
  domain_name               = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  validation_method         = "DNS"

  tags = merge(var.tags, {
    Name = "${var.domain_name}-cert"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.main.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = local.zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 60

  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}
