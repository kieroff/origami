#!/usr/bin/env bash
# ============================================================
# Harpia ERP — Gera certificados TLS para desenvolvimento
# ============================================================
# Uso: bash generate-dev-certs.sh
# Gera:
#   - CA raiz (ca.crt / ca.key)
#   - Certificado edge proxy (server.crt / server.key)
#   - Certificados sidecar mTLS (sidecar.crt / sidecar.key)
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERTS_DIR="${SCRIPT_DIR}"

echo "╔══════════════════════════════════════════════════════╗"
echo "║  Harpia ERP — Gerando certificados de desenvolvimento ║"
echo "╚══════════════════════════════════════════════════════╝"

# ── CA raiz ──────────────────────────────────────────
echo ""
echo "→ Gerando CA raiz..."
openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 \
  -nodes \
  -keyout "${CERTS_DIR}/ca.key" \
  -out "${CERTS_DIR}/ca.crt" \
  -subj "/C=BR/ST=SP/O=Harpia ERP/OU=DevOps/CN=Harpia Dev CA" \
  2>/dev/null

echo "  ✓ ca.crt + ca.key"

# ── Edge Proxy (server) ─────────────────────────────
echo ""
echo "→ Gerando certificado do Edge Proxy..."

cat > "${CERTS_DIR}/server-ext.cnf" <<EOF
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
C = BR
ST = SP
O = Harpia ERP
OU = Edge Proxy
CN = localhost

[v3_req]
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = @alt_names

[alt_names]
DNS.1 = localhost
DNS.2 = envoy-edge
DNS.3 = *.origami.app
DNS.4 = api.origami.app
DNS.5 = web.origami.app
DNS.6 = pdv.origami.app
DNS.7 = mobile.origami.app
DNS.8 = envoy-edge.origami.svc.cluster.local
IP.1 = 127.0.0.1
IP.2 = 0.0.0.0
EOF

openssl req -newkey rsa:2048 -sha256 \
  -nodes \
  -keyout "${CERTS_DIR}/server.key" \
  -out "${CERTS_DIR}/server.csr" \
  -config "${CERTS_DIR}/server-ext.cnf" \
  2>/dev/null

openssl x509 -req -sha256 -days 365 \
  -in "${CERTS_DIR}/server.csr" \
  -CA "${CERTS_DIR}/ca.crt" \
  -CAkey "${CERTS_DIR}/ca.key" \
  -CAcreateserial \
  -out "${CERTS_DIR}/server.crt" \
  -extensions v3_req \
  -extfile "${CERTS_DIR}/server-ext.cnf" \
  2>/dev/null

echo "  ✓ server.crt + server.key"

# ── Sidecar mTLS ────────────────────────────────────
echo ""
echo "→ Gerando certificados do Sidecar mTLS..."

cat > "${CERTS_DIR}/sidecar-ext.cnf" <<EOF
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
C = BR
ST = SP
O = Harpia ERP
OU = Service Mesh
CN = origami-sidecar

[v3_req]
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = @alt_names

[alt_names]
DNS.1 = api
DNS.2 = bff-web
DNS.3 = bff-pdv
DNS.4 = bff-mobile
DNS.5 = notification-service
DNS.6 = audit-log-service
DNS.7 = file-service
DNS.8 = search-service
DNS.9 = decision-service
DNS.10 = data-lifecycle-service
DNS.11 = sharing-service
DNS.12 = *.origami.svc.cluster.local
IP.1 = 127.0.0.1
EOF

openssl req -newkey rsa:2048 -sha256 \
  -nodes \
  -keyout "${CERTS_DIR}/sidecar.key" \
  -out "${CERTS_DIR}/sidecar.csr" \
  -config "${CERTS_DIR}/sidecar-ext.cnf" \
  2>/dev/null

openssl x509 -req -sha256 -days 365 \
  -in "${CERTS_DIR}/sidecar.csr" \
  -CA "${CERTS_DIR}/ca.crt" \
  -CAkey "${CERTS_DIR}/ca.key" \
  -CAcreateserial \
  -out "${CERTS_DIR}/sidecar.crt" \
  -extensions v3_req \
  -extfile "${CERTS_DIR}/sidecar-ext.cnf" \
  2>/dev/null

echo "  ✓ sidecar.crt + sidecar.key"

# ── Limpar arquivos temporários ──────────────────────
rm -f "${CERTS_DIR}"/*.csr "${CERTS_DIR}"/*.cnf "${CERTS_DIR}"/*.srl

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║  Certificados gerados com sucesso em:                ║"
echo "║  ${CERTS_DIR}                                        ║"
echo "║                                                      ║"
echo "║  Arquivos:                                           ║"
echo "║    ca.crt / ca.key          — CA raiz                ║"
echo "║    server.crt / server.key  — Edge proxy (TLS)       ║"
echo "║    sidecar.crt / sidecar.key — Mesh mTLS             ║"
echo "╚══════════════════════════════════════════════════════╝"
