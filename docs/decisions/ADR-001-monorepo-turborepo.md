# ADR-001: Monorepo com pnpm + Turborepo

## Status

Aceito

## Contexto

Precisávamos de uma estratégia para gerenciar múltiplos pacotes (API, BFFs, frontends, serviços, bibliotecas compartilhadas) de forma coesa.

## Decisão

Adotamos monorepo com pnpm workspaces para gerenciamento de dependências e Turborepo para orquestração de builds.

## Consequências

### Positivas

- Compartilhamento de código facilitado via `packages/*`
- Builds incrementais e cache com Turborepo
- PR atômicos que cruzam fronteiras de pacotes
- Dependências unificadas reduzem drift de versões

### Negativas

- CI precisa de estratégias de cache para não ser lento
- pnpm-lock.yaml pode gerar conflitos em PRs grandes
