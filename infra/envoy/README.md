# Envoy Proxy — Harpia ERP

## Arquitetura

```
                    ┌─────────────────────────────────────────────┐
                    │              ENVOY EDGE PROXY               │
                    │  (TLS · Rate Limit · Auth · Roteamento)     │
                    │                                             │
  Internet ────►   │  :443 (HTTPS)  ─────► :8080 (admin)         │
                    │                                             │
                    │  /web/*   ──► bff-web:3000                  │
                    │  /pdv/*   ──► bff-pdv:3000                  │
                    │  /mobile/*──► bff-mobile:3000               │
                    │  /api/*   ──► api:3000                      │
                    │  /health  ──► local health                  │
                    └─────────────────────────────────────────────┘
                                         │
                    ┌────────────────────┴────────────────────────┐
                    │           SERVICE MESH (Sidecar)            │
                    │                                             │
                    │  api ◄──► envoy-sidecar                     │
                    │  bff-web ◄──► envoy-sidecar                 │
                    │  bff-pdv ◄──► envoy-sidecar                 │
                    │  bff-mobile ◄──► envoy-sidecar              │
                    │  services/* ◄──► envoy-sidecar              │
                    └─────────────────────────────────────────────┘
```

## Componentes

### 1. Edge Proxy (`edge/`)

- **TLS Termination**: certificados em `certs/` (auto-gerados para dev, Let's Encrypt para prod)
- **Rate Limiting**: configuração local + serviço externo via gRPC
- **Roteamento por Canal**: prefixo de path direciona para o BFF correto
- **JWT Authentication**: validação de token na borda via filtro HTTP Lua/ext_authz
- **Circuit Breaker**: proteção contra cascata de falhas

### 2. Service Mesh Sidecar (`sidecar/`)

- **mTLS**: comunicação interna cifrada entre serviços
- **Load Balancing**: round-robin / least-request entre réplicas
- **Retry / Timeout**: políticas por serviço
- **Observabilidade**: métricas exportadas para Prometheus

### 3. Rate Limit Service (`ratelimit/`)

- Serviço gRPC dedicado para rate limiting distribuído
- Usa Redis como backend para contadores compartilhados
- Políticas por canal (web/pdv/mobile) e por endpoint

## Arquivos

```
envoy/
├── edge/
│   ├── envoy-edge.yaml          # Configuração principal do edge proxy
│   └── route-descriptors.yaml   # Descritores de rota para rate limit
├── sidecar/
│   ├── envoy-sidecar.yaml       # Configuração do sidecar proxy
│   └── bootstrap.yaml           # Bootstrap para sidecar injection
├── ratelimit/
│   ├── config.yaml              # Políticas de rate limiting
│   └── Dockerfile               # Rate limit service container
├── certs/
│   └── generate-dev-certs.sh    # Script para gerar certs de desenvolvimento
├── docker-compose.envoy.yml     # Compose para ambiente de desenvolvimento
├── Dockerfile.edge              # Dockerfile do edge proxy
├── Dockerfile.sidecar           # Dockerfile do sidecar
└── README.md
```

## Uso Local

```bash
# Gerar certificados de desenvolvimento
cd infra/envoy/certs && bash generate-dev-certs.sh

# Subir Envoy edge + rate limit
docker compose -f docker-compose.envoy.yml up -d

# Testar roteamento
curl -k https://localhost:10443/api/health
curl -k https://localhost:10443/web/health
curl -k https://localhost:10443/pdv/health
curl -k https://localhost:10443/mobile/health

# Admin dashboard
curl http://localhost:9901/stats
```

## Kubernetes

Manifests em `../k8s/base/envoy/` e `../k8s/apps/envoy-edge/`.
