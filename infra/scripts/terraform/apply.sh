#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Terraform Apply Script — aplica em um ambiente específico
# 
# Uso: ./apply.sh <environment> [extra terraform args]
# Ex:  ./apply.sh dev
#      ./apply.sh prod -auto-approve
# ─────────────────────────────────────────────────────────────
set -euo pipefail

ENV="${1:?Uso: $0 <dev|staging|prod> [terraform args...]}"
shift

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/../../terraform/envs/$ENV"

if [ ! -d "$TF_DIR" ]; then
  echo "❌ Ambiente '$ENV' não encontrado em $TF_DIR"
  exit 1
fi

echo "═══════════════════════════════════════════════════"
echo "  Harpia ERP — Terraform Apply"
echo "  Ambiente: $ENV"
echo "  Diretório: $TF_DIR"
echo "═══════════════════════════════════════════════════"
echo ""

cd "$TF_DIR"

# Init (se necessário)
if [ ! -d ".terraform" ]; then
  echo "→ terraform init..."
  terraform init
  echo ""
fi

# Plan
echo "→ terraform plan..."
terraform plan -out=tfplan "$@"
echo ""

# Confirm (se não tem -auto-approve)
if [[ " $* " != *"-auto-approve"* ]]; then
  read -p "Aplicar o plano acima? (yes/no): " CONFIRM
  if [ "$CONFIRM" != "yes" ]; then
    echo "Cancelado."
    rm -f tfplan
    exit 0
  fi
fi

# Apply
echo "→ terraform apply..."
terraform apply tfplan
rm -f tfplan

echo ""
echo "✓ Apply concluído para ambiente: $ENV"
