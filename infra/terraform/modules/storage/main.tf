# ─────────────────────────────────────────────────────────────
# Módulo: Storage (S3 Object Storage)
# Provider: AWS S3 (troque para azurerm_storage_account /
#           google_storage_bucket para Azure/GCP)
# ─────────────────────────────────────────────────────────────

resource "aws_s3_bucket" "buckets" {
  for_each = var.buckets

  bucket = "${var.name_prefix}-${each.key}"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}

resource "aws_s3_bucket_versioning" "buckets" {
  for_each = { for k, v in var.buckets : k => v if v.versioning }

  bucket = aws_s3_bucket.buckets[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "buckets" {
  for_each = { for k, v in var.buckets : k => v if v.lifecycle_days > 0 }

  bucket = aws_s3_bucket.buckets[each.key].id

  rule {
    id     = "auto-cleanup"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = each.value.lifecycle_days
      storage_class = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = each.value.lifecycle_days
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "buckets" {
  for_each = var.buckets

  bucket = aws_s3_bucket.buckets[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.kms_key_arn != "" ? "aws:kms" : "AES256"
      kms_master_key_id = var.kms_key_arn != "" ? var.kms_key_arn : null
    }
  }
}

resource "aws_s3_bucket_public_access_block" "buckets" {
  for_each = var.buckets

  bucket                  = aws_s3_bucket.buckets[each.key].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ── IAM Policy para acesso dos pods via IRSA ─────────────────

data "aws_iam_policy_document" "s3_access" {
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
    ]
    resources = flatten([
      for bucket in aws_s3_bucket.buckets : [
        bucket.arn,
        "${bucket.arn}/*"
      ]
    ])
  }
}

resource "aws_iam_policy" "s3_access" {
  name   = "${var.name_prefix}-s3-access"
  policy = data.aws_iam_policy_document.s3_access.json

  tags = var.tags
}
