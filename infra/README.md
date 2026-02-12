# Infraestrutura - Evania

Configuração de infraestrutura local para desenvolvimento com automação completa e healthchecks.

## 📦 Serviços Disponíveis

| Serviço        | Porta                     | Credenciais            | Interface Web         |
| -------------- | ------------------------- | ---------------------- | --------------------- |
| **PostgreSQL** | 5432                      | `origami` / `origami`  | -                     |
| **Redis**      | 6379                      | Senha: `origami@2025!` | -                     |
| **Vault**      | 8200                      | Token: `dev-root`      | http://localhost:8200 |
| **MailHog**    | 1025 (SMTP)<br>8025 (Web) | -                      | http://localhost:8025 |

## 🚀 Inicialização Rápida

### Primeira vez (setup completo)

```bash
# Sobe containers, aguarda healthchecks e inicializa Vault
pnpm infra:init
```

### Uso diário

```bash
# Subir infraestrutura
pnpm infra:up

# Iniciar aplicação (valida infra automaticamente)
pnpm dev
```

## 📜 Comandos Disponíveis

### Gerenciamento de Containers

```bash
# Subir todos os serviços (aguarda healthchecks)
pnpm infra:up

# Parar todos os serviços
pnpm infra:down

# Reiniciar infraestrutura
pnpm infra:restart

# Ver status dos containers
pnpm infra:status

# Ver logs em tempo real
pnpm infra:logs

# Verificar saúde dos serviços
pnpm infra:health
```

### Banco de Dados

```bash
# Criar backup
pnpm db:backup

# Restaurar backup
pnpm db:restore infra/backup/postgres/origami_20260109_120000.dump
```

## 🏥 Healthchecks

Todos os serviços possuem healthchecks configurados:

- **PostgreSQL**: Verifica conectividade a cada 5s
- **Redis**: Testa comandos a cada 5s
- **Vault**: Verifica status a cada 5s
- **MailHog**: Testa interface web a cada 10s

Os apps (`api`, `web`, `panel`) validam automaticamente a saúde da infraestrutura antes de iniciar quando você usa `pnpm dev`.

## 🔐 Acessar Secrets do Vault

```bash
export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=dev-root

# Listar secrets da API
vault kv get secret/api/database
vault kv get secret/api/jwt
vault kv get secret/api/smtp
```

## 🔧 Configuração da API

1. Copie o arquivo `.env.example` para `.env`:

   ```bash
   cp apps/api/.env.example apps/api/.env
   ```

2. As credenciais padrão já estão alinhadas com o docker-compose

3. Para usar secrets do Vault em produção, integre uma biblioteca como:
   - `node-vault` (Node.js)
   - `@nestjs/config` + custom loader

## ✅ Garantias de Deploy

O sistema garante que:

1. ✅ Todos os containers iniciam na ordem correta
2. ✅ Healthchecks validam que os serviços estão funcionando
3. ✅ Apps só iniciam quando a infraestrutura está saudável
4. ✅ Timeout de 60s para aguardar serviços (configurável)
5. ✅ Feedback visual do status de cada serviço

## 🛠️ Comandos Docker Úteis

```bash
# Ver logs de um serviço específico
cd infra && docker-compose logs -f postgres

# Reiniciar um serviço
cd infra && docker-compose restart redis

# Entrar no container PostgreSQL
docker exec -it origami-postgres psql -U origami -d origamidb

# Entrar no container Redis
docker exec -it origami-redis redis-cli
```

## 📝 Notas

- **Windows**: Scripts bash requerem Git Bash ou WSL
- **Vault**: Modo DEV não é seguro para produção (dados na memória)
- **MailHog**: Captura emails sem enviar (útil para testes)
- **Redis**: Persistência habilitada em `redis.conf`
- **Healthchecks**: Configurados para detecção rápida de problemas

## 🔍 Troubleshooting

### Porta já em uso

```bash
# Verificar processo usando a porta
netstat -ano | findstr :5432

# Parar o serviço conflitante ou alterar porta no docker-compose.yml
```

### Vault não inicializa

```bash
# Recriar container
pnpm infra:down
pnpm infra:up

# Aguardar healthcheck e executar init novamente
pnpm infra:init
```

### PostgreSQL não conecta

```bash
# Verificar se está rodando e saudável
pnpm infra:status

# Ver logs detalhados
cd infra && docker-compose logs postgres
```

### Healthcheck timeout

```bash
# Ver logs para identificar o problema
pnpm infra:logs

# Aumentar timeout no script health-check.sh (MAX_WAIT)
```

## 🎯 Workflow Recomendado

1. **Primeira vez**: `pnpm infra:init` (setup completo)
2. **Desenvolvimento**:
   - `pnpm infra:up` (se ainda não estiver rodando)
   - `pnpm dev` (valida infra + inicia apps)
3. **Fim do dia**: `pnpm infra:down` (opcional, economiza recursos)
4. **Problemas**: `pnpm infra:logs` para investigar

---

## ☁️ Terraform — Infraestrutura Cloud

O Terraform provisiona toda a infraestrutura cloud do origami ERP.

### Arquitetura

```
terraform/
├── main.tf              # Composição de todos os módulos
├── variables.tf         # Variáveis globais
├── outputs.tf           # Outputs globais
├── locals.tf            # Tags, naming, sizing por ambiente
├── versions.tf          # Providers e versões
├── backend.tf           # Documentação do state remoto
├── modules/
│   ├── network/         # VPC, subnets, security groups, NAT
│   ├── kubernetes/      # EKS cluster, node groups, OIDC, addons
│   ├── databases/       # RDS PostgreSQL + ElastiCache Redis
│   ├── storage/         # S3 buckets (files, backups)
│   ├── registry/        # ECR repositories (15 serviços)
│   ├── dns/             # Route53 zones + ACM certificates
│   ├── security/        # KMS, IAM roles, IRSA, ESO
│   ├── messaging/       # NATS via Helm
│   └── observability/   # Prometheus, Grafana, OTEL, ArgoCD,
│                        # NGINX Ingress, cert-manager, ESO
└── envs/
    ├── dev/             # VPC 10.0.0.0/16, t3.medium, db.t3.micro
    ├── staging/         # VPC 10.1.0.0/16, t3.large, db.t3.small
    └── prod/            # VPC 10.2.0.0/16, t3.xlarge, db.r6g.large, Multi-AZ
```

### Pré-requisitos

1. **AWS CLI** configurado com credenciais
2. **Terraform** >= 1.7.0
3. **kubectl** instalado

### Quick Start

```bash
# 1. Bootstrap (criar bucket S3 + DynamoDB para state)
chmod +x infra/scripts/terraform/bootstrap.sh
./infra/scripts/terraform/bootstrap.sh

# 2. Deploy dev
cd infra/terraform/envs/dev
terraform init
terraform plan
terraform apply

# 3. Configurar kubectl
$(terraform output -raw kubeconfig_command)
```

### Ambientes

| Ambiente    | VPC CIDR    | Nodes            | PostgreSQL                     | Redis               | Spot |
| ----------- | ----------- | ---------------- | ------------------------------ | ------------------- | ---- |
| **dev**     | 10.0.0.0/16 | 1-3 × t3.medium  | db.t3.micro (20GB)             | cache.t3.micro × 1  | ✅   |
| **staging** | 10.1.0.0/16 | 2-5 × t3.large   | db.t3.small (50GB)             | cache.t3.small × 1  | ❌   |
| **prod**    | 10.2.0.0/16 | 3-10 × t3.xlarge | db.r6g.large (100GB, Multi-AZ) | cache.r6g.large × 2 | ❌   |

### Multi-cloud

O Terraform é estruturado para facilitar troca de provider:

- **Interfaces estáveis**: variáveis e outputs padronizados nos módulos
- **Implementação isolada**: cada módulo contém a implementação AWS
- **Comentários de migração**: indicam equivalentes Azure/GCP em cada módulo
- Para migrar: troque os resources dentro de cada módulo mantendo as interfaces

### Scripts Auxiliares

```bash
# Bootstrap (criar state remoto)
./infra/scripts/terraform/bootstrap.sh [region]

# Apply com confirmação
./infra/scripts/terraform/apply.sh <dev|staging|prod>

# Destroy (prod requer confirmação extra)
./infra/scripts/terraform/destroy.sh <dev|staging|prod>
```
