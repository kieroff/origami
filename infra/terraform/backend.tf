# ─────────────────────────────────────────────────────────────
# Harpia ERP — Backend Configuration
# ─────────────────────────────────────────────────────────────
# O backend é configurado por ambiente em envs/*/main.tf.
# Este arquivo define a estrutura do state remoto.
#
# Para criar o bucket S3 e DynamoDB table de locks, use o
# script bootstrap: infra/scripts/terraform/bootstrap.sh
#
# Backend S3:
#   bucket:         harpia-terraform-state
#   key:            <env>/terraform.tfstate
#   region:         sa-east-1
#   encrypt:        true
#   dynamodb_table: harpia-terraform-locks
# ─────────────────────────────────────────────────────────────
#
# NOTA: Não declare backend {} aqui. Cada env declara o seu.
# Este arquivo serve como documentação da estratégia de state.