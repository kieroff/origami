# ─────────────────────────────────────────────────────────────
# Módulo: Security (IAM, KMS, External Secrets)
# ─────────────────────────────────────────────────────────────

# ── KMS Key para encryption de dados ────────────────────────

resource "aws_kms_key" "main" {
  description             = "Harpia ERP encryption key"
  deletion_window_in_days = var.is_production ? 30 : 7
  enable_key_rotation     = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-kms"
  })
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.name_prefix}"
  target_key_id = aws_kms_key.main.key_id
}

# ── IRSA Role para pods acessarem SSM/Secrets Manager ───────

data "aws_iam_policy_document" "app_pods_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringLike"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:harpia:*"]
    }
  }
}

resource "aws_iam_role" "app_pods" {
  name               = "${var.name_prefix}-app-pods-role"
  assume_role_policy = data.aws_iam_policy_document.app_pods_assume_role.json

  tags = var.tags
}

# Policy: acesso a SSM Parameters
data "aws_iam_policy_document" "ssm_read" {
  statement {
    effect = "Allow"
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
    ]
    resources = ["arn:aws:ssm:*:*:parameter/${var.name_prefix}/*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.main.arn]
  }
}

resource "aws_iam_policy" "ssm_read" {
  name   = "${var.name_prefix}-ssm-read"
  policy = data.aws_iam_policy_document.ssm_read.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "app_pods_ssm" {
  role       = aws_iam_role.app_pods.name
  policy_arn = aws_iam_policy.ssm_read.arn
}

# Policy: acesso a S3 (para file-service)
resource "aws_iam_role_policy_attachment" "app_pods_s3" {
  count      = var.s3_access_policy_arn != "" ? 1 : 0
  role       = aws_iam_role.app_pods.name
  policy_arn = var.s3_access_policy_arn
}

# ── IRSA Role para External Secrets Operator ────────────────

data "aws_iam_policy_document" "eso_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:external-secrets:external-secrets"]
    }
  }
}

resource "aws_iam_role" "eso" {
  name               = "${var.name_prefix}-eso-role"
  assume_role_policy = data.aws_iam_policy_document.eso_assume_role.json

  tags = var.tags
}

data "aws_iam_policy_document" "eso_policy" {
  statement {
    effect = "Allow"
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]
    resources = ["*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.main.arn]
  }
}

resource "aws_iam_policy" "eso" {
  name   = "${var.name_prefix}-eso-policy"
  policy = data.aws_iam_policy_document.eso_policy.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "eso" {
  role       = aws_iam_role.eso.name
  policy_arn = aws_iam_policy.eso.arn
}
