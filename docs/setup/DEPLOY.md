# 🚀 Guia de Deploy - Ambiente de Desenvolvimento

## ⚡ Quick Start

```bash
# Setup inicial completo (primeira vez)
pnpm infra:init

# Iniciar desenvolvimento
pnpm dev
```

## 📦 Comandos de Infraestrutura

### Gerenciamento Básico

```bash
# Subir toda a infraestrutura (com validação de saúde)
pnpm infra:up

# Parar toda a infraestrutura
pnpm infra:down

# Reiniciar infraestrutura
pnpm infra:restart

# Verificar status dos containers
pnpm infra:status

# Ver logs em tempo real
pnpm infra:logs

# Verificar saúde dos serviços
pnpm infra:health
```

### Setup Completo

```bash
# Sobe containers + inicializa Vault com secrets
pnpm infra:init
```

### Banco de Dados

```bash
# Criar backup
pnpm db:backup

# Restaurar backup
pnpm db:restore infra/backup/postgres/origami_YYYYMMDD_HHMMSS.dump
```

## 🏥 Healthchecks Automáticos

Todos os serviços possuem healthchecks configurados:

| Serviço    | Intervalo | Timeout | Retries | Start Period |
| ---------- | --------- | ------- | ------- | ------------ |
| PostgreSQL | 5s        | 5s      | 5       | 10s          |
| Redis      | 5s        | 3s      | 5       | 5s           |
| Vault      | 5s        | 3s      | 5       | 10s          |
| MailHog    | 10s       | 5s      | 3       | 5s           |

### Como Funciona

1. **Container inicia** → Status: `starting`
2. **Durante start_period** → Falhas são ignoradas
3. **Após start_period** → Healthcheck começa a contar
4. **Se passar** → Status: `healthy` ✅
5. **Se falhar retries vezes** → Status: `unhealthy` ❌

## 🔄 Fluxo de Desenvolvimento

### 1️⃣ Primeira Vez (Setup)

```bash
# Clone o repositório
git clone <repo-url>
cd origami

# Instale as dependências
pnpm install

# Suba e configure a infraestrutura
pnpm infra:init

# Você verá:
# ✅ Containers iniciados
# ⏳ Aguardando healthchecks...
# ✅ Todos os serviços saudáveis
# 🔐 Vault inicializado
# 🚀 Ambiente pronto!
```

### 2️⃣ Dia a Dia

```bash
# Opção 1: Infraestrutura já está rodando
pnpm dev

# Opção 2: Subir infraestrutura primeiro
pnpm infra:up
pnpm dev

# Os apps validam automaticamente a saúde da infra antes de iniciar
```

### 3️⃣ Fim do Expediente (Opcional)

```bash
# Parar containers para economizar recursos
pnpm infra:down
```

## 🎯 Garantias de Deploy

✅ **Ordem de Inicialização**: Containers sobem na ordem correta  
✅ **Validação de Saúde**: Healthchecks garantem que serviços estão funcionais  
✅ **Timeout Configurável**: Aguarda até 60s por serviços (configurável)  
✅ **Apps Protegidos**: Apps só iniciam quando infraestrutura está saudável  
✅ **Feedback Visual**: Status em tempo real de cada serviço  
✅ **Logs Acessíveis**: Comandos para depuração rápida

## 🔧 Estrutura de Scripts

### package.json (raiz)

```json
{
  "scripts": {
    "infra:up": "Sobe containers + valida saúde",
    "infra:down": "Para todos os containers",
    "infra:restart": "Reinicia infraestrutura",
    "infra:status": "Status dos containers",
    "infra:logs": "Logs em tempo real",
    "infra:health": "Valida saúde dos serviços",
    "infra:init": "Setup completo (containers + Vault)"
  }
}
```

### Apps (api, web, panel)

Cada app valida a infraestrutura antes de iniciar:

```bash
# apps/api/package.json
"dev": "bash ../../infra/scripts/health-check.sh && nest start --watch"

# apps/web/package.json
"dev": "bash ../../infra/scripts/health-check.sh && next dev --port 3000"

# apps/panel/package.json
"dev": "bash ../../infra/scripts/health-check.sh && vite"
```

## 🐛 Troubleshooting

### Container não fica healthy

```bash
# Ver logs específicos
cd infra
docker-compose logs postgres

# Ou usar o comando do root
pnpm infra:logs
```

### Timeout de healthcheck

```bash
# Aumentar timeout em infra/scripts/health-check.sh
MAX_WAIT=120  # de 60s para 120s
```

### Porta já em uso

```bash
# Verificar o que está usando a porta
netstat -ano | findstr :5432

# Ou parar todos os containers
pnpm infra:down

# Depois subir novamente
pnpm infra:up
```

### Vault não inicializa

```bash
# Recriar container
pnpm infra:down
pnpm infra:up

# Executar init manualmente
bash infra/scripts/vault/init.sh
bash infra/scripts/vault/seed.dev.sh
```

## 📊 Monitoramento

### Status Rápido

```bash
pnpm infra:status
```

Saída:

```
NAME              STATUS          PORTS
origami-postgres   Up (healthy)    0.0.0.0:5432->5432/tcp
origami-redis      Up (healthy)    0.0.0.0:6379->6379/tcp
origami-vault      Up (healthy)    0.0.0.0:8200->8200/tcp
origami-mailhog    Up (healthy)    0.0.0.0:1025,8025->1025,8025/tcp
```

### Healthcheck Detalhado

```bash
pnpm infra:health
```

Saída:

```
🔍 Verificando saúde dos serviços...
✅ Todos os containers estão rodando
🏥 Aguardando healthchecks...
✅ Todos os serviços estão saudáveis!

📋 Status dos serviços:
  🐘 PostgreSQL: http://localhost:5432
  🔴 Redis:      redis://localhost:6379
  🔐 Vault:      http://localhost:8200
  📧 MailHog:    http://localhost:8025
```

## 🔐 Acesso aos Serviços

### PostgreSQL

```bash
docker exec -it origami-postgres psql -U origami -d origamidb
```

### Redis

```bash
docker exec -it origami-redis redis-cli
# auth origami@2025!
```

### Vault

```bash
export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=dev-root
vault kv list secret/api
```

### MailHog

```
http://localhost:8025
```

## 📝 Notas Importantes

- ⚠️ **Vault em DEV**: Não usar em produção (dados na memória)
- 💾 **Volumes Persistentes**: Dados do PostgreSQL e Redis são preservados
- 🔄 **Restart Policy**: Containers reiniciam automaticamente (unless-stopped)
- 🌐 **Network**: Todos os serviços na rede `origami_net`
- 🧪 **MailHog**: Captura emails sem enviar (seguro para testes)

## 🎓 Boas Práticas

1. **Sempre use** `pnpm infra:up` em vez de `docker-compose up` diretamente
2. **Verifique a saúde** antes de reportar problemas: `pnpm infra:health`
3. **Consulte logs** quando algo falhar: `pnpm infra:logs`
4. **Backup regular** do banco: `pnpm db:backup`
5. **Documente mudanças** na infraestrutura neste arquivo

## 🚦 Indicadores de Status

| Emoji | Significado            |
| ----- | ---------------------- |
| ✅    | Serviço saudável       |
| ⏳    | Aguardando healthcheck |
| ❌    | Serviço com problema   |
| 🔍    | Verificando status     |
| 📦    | Containers             |
| 🏥    | Healthchecks           |
| 🚀    | Pronto para uso        |
