#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Terraform Destroy Script — destrói um ambiente
# Uso: ./destroy.sh <dev|staging|prod>
# ─────────────────────────────────────────────────────────────
set -euo pipefail

ENV="${1:?Uso: $0 <dev|staging|prod>}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/../../terraform/envs/$ENV"

if [ ! -d "$TF_DIR" ]; then
  echo "❌ Ambiente '$ENV' não encontrado"
  exit 1
fi

if [ "$ENV" = "prod" ]; then
  echo "⚠️  ATENÇÃO: Você está prestes a destruir o ambiente de PRODUÇÃO!"
  read -p "Digite 'destroy-prod' para confirmar: " CONFIRM
  if [ "$CONFIRM" != "destroy-prod" ]; then
    echo "Cancelado."
    exit 0
  fi
fi

cd "$TF_DIR"
terraform init -input=false
terraform destroy
