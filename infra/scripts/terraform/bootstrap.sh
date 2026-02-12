#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Bootstrap: Cria recursos necessários para o Terraform state
# (S3 bucket + DynamoDB table para locking)
# 
# Uso: ./bootstrap.sh [region]
# ─────────────────────────────────────────────────────────────
set -euo pipefail

REGION="${1:-sa-east-1}"
BUCKET_NAME="origami-terraform-state"
DYNAMO_TABLE="origami-terraform-locks"

echo "═══════════════════════════════════════════════════"
echo "  Harpia ERP — Terraform Bootstrap"
echo "  Region: $REGION"
echo "═══════════════════════════════════════════════════"

# ── Criar bucket S3 para state ───────────────────────────────
echo ""
echo "→ Criando S3 bucket: $BUCKET_NAME"

if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
  echo "  ✓ Bucket já existe"
else
  if [ "$REGION" = "us-east-1" ]; then
    aws s3api create-bucket \
      --bucket "$BUCKET_NAME" \
      --region "$REGION"
  else
    aws s3api create-bucket \
      --bucket "$BUCKET_NAME" \
      --region "$REGION" \
      --create-bucket-configuration LocationConstraint="$REGION"
  fi
  echo "  ✓ Bucket criado"
fi

# Habilitar versionamento
aws s3api put-bucket-versioning \
  --bucket "$BUCKET_NAME" \
  --versioning-configuration Status=Enabled
echo "  ✓ Versionamento habilitado"

# Habilitar encryption
aws s3api put-bucket-encryption \
  --bucket "$BUCKET_NAME" \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'
echo "  ✓ Encryption habilitada"

# Bloquear acesso público
aws s3api put-public-access-block \
  --bucket "$BUCKET_NAME" \
  --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
echo "  ✓ Acesso público bloqueado"

# ── Criar DynamoDB table para locking ────────────────────────
echo ""
echo "→ Criando DynamoDB table: $DYNAMO_TABLE"

if aws dynamodb describe-table --table-name "$DYNAMO_TABLE" --region "$REGION" >/dev/null 2>&1; then
  echo "  ✓ Tabela já existe"
else
  aws dynamodb create-table \
    --table-name "$DYNAMO_TABLE" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "$REGION" \
    --tags Key=Project,Value=origami Key=ManagedBy,Value=terraform

  aws dynamodb wait table-exists --table-name "$DYNAMO_TABLE" --region "$REGION"
  echo "  ✓ Tabela criada"
fi

echo ""
echo "═══════════════════════════════════════════════════"
echo "  ✓ Bootstrap completo!"
echo ""
echo "  Próximos passos:"
echo "    cd infra/terraform/envs/dev"
echo "    terraform init"
echo "    terraform plan"
echo "═══════════════════════════════════════════════════"
