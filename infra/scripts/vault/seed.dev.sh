#!/usr/bin/env bash
set -e

export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=dev-root

echo "▶ Seeding API secrets (DEV)..."

vault kv put secret/api/database \
  HOST=postgres \
  PORT=5432 \
  USER=origami \
  PASSWORD=origami \
  NAME=origamidb

vault kv put secret/api/jwt \
  SECRET=dev_jwt_secret \
  EXPIRES_IN=3600

vault kv put secret/api/smtp \
  HOST=mailhog \
  PORT=1025 \
  USER=dev \
  PASSWORD=dev

echo "✔ Seed DEV completed"
