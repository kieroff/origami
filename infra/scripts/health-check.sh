#!/bin/bash

# Script de verificação de saúde dos serviços
# Verifica se todos os containers estão healthy antes de prosseguir

set -e

COMPOSE_FILE="infra/docker-compose.yml"
MAX_WAIT=60  # segundos
CHECK_INTERVAL=2  # segundos

echo "🔍 Verificando saúde dos serviços..."
echo ""

# Função para verificar status do container
check_container_health() {
    local container_name=$1
    local status=$(docker inspect --format='{{.State.Health.Status}}' "$container_name" 2>/dev/null || echo "none")
    echo "$status"
}

# Lista de containers para verificar
declare -A CONTAINERS=(
    ["evania-postgres"]="PostgreSQL"
    ["evania-redis"]="Redis"
    ["evania-vault"]="Vault"
    ["evania-mailhog"]="MailHog"
)

# Verificar se os containers estão rodando
echo "📦 Verificando se os containers estão rodando..."
for container in "${!CONTAINERS[@]}"; do
    if ! docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        echo "❌ Container ${CONTAINERS[$container]} ($container) não está rodando"
        echo ""
        echo "Execute: pnpm infra:up"
        exit 1
    fi
done
echo "✅ Todos os containers estão rodando"
echo ""

# Aguardar até que todos os containers estejam healthy
echo "🏥 Aguardando healthchecks..."
elapsed=0
all_healthy=false

while [ $elapsed -lt $MAX_WAIT ]; do
    all_healthy=true
    
    for container in "${!CONTAINERS[@]}"; do
        health=$(check_container_health "$container")
        
        if [ "$health" != "healthy" ]; then
            all_healthy=false
            echo "⏳ ${CONTAINERS[$container]}: $health (${elapsed}s/${MAX_WAIT}s)"
        fi
    done
    
    if [ "$all_healthy" = true ]; then
        break
    fi
    
    sleep $CHECK_INTERVAL
    elapsed=$((elapsed + CHECK_INTERVAL))
done

echo ""

if [ "$all_healthy" = true ]; then
    echo "✅ Todos os serviços estão saudáveis!"
    echo ""
    echo "📋 Status dos serviços:"
    echo "  🐘 PostgreSQL: http://localhost:5432"
    echo "  🔴 Redis:      redis://localhost:6379"
    echo "  🔐 Vault:      http://localhost:8200 (token: dev-root)"
    echo "  📧 MailHog:    http://localhost:8025"
    echo ""
    echo "🚀 Ambiente pronto para desenvolvimento!"
    exit 0
else
    echo "❌ Timeout: alguns serviços não ficaram saudáveis em ${MAX_WAIT}s"
    echo ""
    echo "Status final:"
    for container in "${!CONTAINERS[@]}"; do
        health=$(check_container_health "$container")
        echo "  ${CONTAINERS[$container]}: $health"
    done
    echo ""
    echo "Verifique os logs: pnpm infra:logs"
    exit 1
fi
