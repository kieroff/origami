# ─────────────────────────────────────────────────────────────
# Módulo: Container Registry (ECR)
# Provider: AWS ECR (troque para azurerm_container_registry /
#           google_artifact_registry para Azure/GCP)
# ─────────────────────────────────────────────────────────────

locals {
  repositories = [
    "api",
    "auth-server",
    "bff-web",
    "bff-pdv",
    "bff-mobile",
    "envoy-edge",
    "envoy-sidecar",
    "ratelimit",
    "search-service",
    "sharing-service",
    "file-service",
    "notification-service",
    "decision-service",
    "data-lifecycle-service",
    "audit-log-service",
  ]
}

resource "aws_ecr_repository" "repos" {
  for_each = toset(local.repositories)

  name                 = "${var.name_prefix}/${each.value}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}/${each.value}"
  })
}

# ── Lifecycle policy (limpar imagens antigas) ────────────────

resource "aws_ecr_lifecycle_policy" "repos" {
  for_each   = toset(local.repositories)
  repository = aws_ecr_repository.repos[each.value].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 20 tagged images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 20
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Remove untagged images older than 7 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 7
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
