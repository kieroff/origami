#!/usr/bin/env bash
set -e

export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=dev-root

echo "▶ Enabling KV secrets engine..."
vault secrets enable -path=secret kv-v2 || true

echo "▶ Creating policies..."

vault policy write api-policy - <<EOF
path "secret/data/api/*" {
  capabilities = ["read"]
}
EOF

vault policy write admin-policy - <<EOF
path "secret/data/admin/*" {
  capabilities = ["read"]
}
EOF

echo "▶ Enabling AppRole auth..."
vault auth enable approle || true

echo "▶ Creating AppRole for API..."
vault write auth/approle/role/api \
  token_policies="api-policy" \
  token_ttl=1h \
  token_max_ttl=4h

echo "✔ Vault initialized"
