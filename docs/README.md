# 📚 Documentação Origami

Bem-vindo à documentação do projeto Origami! Esta pasta contém toda a documentação técnica, decisões arquiteturais, guias de setup e padrões de projeto.

## 📑 Índice

### 🏗️ [Arquitetura](./architecture/)

Visão geral da arquitetura do sistema, stack tecnológico e diagramas.

- [README.md](./architecture/README.md) - Visão geral da arquitetura

### 📋 [Decisões de Arquitetura (ADRs)](./decisions/)

Documentação de decisões técnicas importantes seguindo o padrão Architecture Decision Record.

- [ADR-001: Monorepo com Turborepo](./decisions/ADR-001-monorepo-turborepo.md)
- [ADR-002: NestJS API Gateway](./decisions/ADR-002-nestjs-api-gateway.md)
- [ADR-003: NATS Event-Driven](./decisions/ADR-003-nats-event-driven.md)
- [ADR-004: JWT + RBAC Auth](./decisions/ADR-004-jwt-rbac-auth.md)
- [ADR-005: Vitest como Framework de Testes](./decisions/ADR-005-vitest-test-framework.md) ⭐ **Novo!**

### 🚀 [Setup e Configuração](./setup/)

Guias práticos de configuração e setup do ambiente de desenvolvimento.

- [SETUP-STATUS.md](./setup/SETUP-STATUS.md) - Checklist de validação completo
- [PRISMA.md](./setup/PRISMA.md) - Guia completo do Prisma ORM
- [TESTING.md](./setup/TESTING.md) - Guia completo de testes com Vitest ⭐ **Novo!**
- [MIGRATION-JEST-VITEST.md](./setup/MIGRATION-JEST-VITEST.md) - Detalhes da migração Jest → Vitest ⭐ **Novo!**
- [COMMITS.md](./setup/COMMITS.md) - Convenções de commits
- [DEPLOY.md](./setup/DEPLOY.md) - Guia de deploy e infraestrutura

### 🎨 [Padrões e Qualidade](./patterns/)

Padrões de código, melhores práticas e guias de estilo.

- [CODE-QUALITY.md](./patterns/CODE-QUALITY.md) - Padrões de qualidade de código

## 🔍 Início Rápido

### Novo Desenvolvedor?

1. **Ambiente**: Leia [SETUP-STATUS.md](./setup/SETUP-STATUS.md) para configurar o ambiente
2. **Arquitetura**: Entenda a estrutura em [architecture/README.md](./architecture/README.md)
3. **Banco de Dados**: Configure o Prisma seguindo [PRISMA.md](./setup/PRISMA.md)
4. **Testes**: Aprenda a testar com [TESTING.md](./setup/TESTING.md)
5. **Commits**: Siga as convenções em [COMMITS.md](./setup/COMMITS.md)

### Procurando Algo Específico?

| Tópico                | Documento                         |
| --------------------- | --------------------------------- |
| Por que escolhemos X? | [decisions/](./decisions/) (ADRs) |
| Como configurar Y?    | [setup/](./setup/)                |
| Como escrever testes? | [TESTING.md](./setup/TESTING.md)  |
| Como fazer deploy?    | [DEPLOY.md](./setup/DEPLOY.md)    |
| Padrões de código?    | [patterns/](./patterns/)          |
| Arquitetura geral?    | [architecture/](./architecture/)  |

## 🆕 Últimas Atualizações

### 13 de Fevereiro de 2026

#### ✨ Migração para Vitest

- ✅ Framework de testes migrado de Jest para Vitest
- ✅ Performance 10x melhor com suporte nativo a ESM
- ✅ Documentação completa criada:
  - [ADR-005: Vitest](./decisions/ADR-005-vitest-test-framework.md)
  - [TESTING.md](./setup/TESTING.md)
  - [MIGRATION-JEST-VITEST.md](./setup/MIGRATION-JEST-VITEST.md)

## 📊 Status do Projeto

### ✅ Configurado e Funcionando

- [x] Monorepo com pnpm + Turborepo
- [x] NestJS 11 API Gateway
- [x] Prisma 6 ORM com PostgreSQL 16
- [x] Redis 7 para cache e filas
- [x] Vitest 3 para testes (unitários + E2E)
- [x] JWT + RBAC Auth
- [x] Docker Compose para infraestrutura local
- [x] ESM nativo (module: nodenext)

### 🚧 Em Desenvolvimento

- [ ] NATS para comunicação event-driven
- [ ] BFFs para cada frontend
- [ ] Frontend Next.js
- [ ] CI/CD completo
- [ ] Observabilidade (OpenTelemetry)

## 🛠️ Stack Tecnológico

### Backend

- **Runtime**: Node.js 24
- **Framework**: NestJS 11
- **Linguagem**: TypeScript 5.7 (module: nodenext, target: ES2023)
- **ORM**: Prisma 6
- **Cache**: Redis 7 (ioredis)
- **Filas**: BullMQ 5
- **Testes**: Vitest 3 ⭐
- **Auth**: JWT + bcrypt

### Frontend (Planejado)

- **Web**: Next.js 16 + React 19
- **Mobile**: React Native + Expo
- **API Layer**: tRPC 11

### Infraestrutura

- **Database**: PostgreSQL 16
- **Cache/Queue**: Redis 7
- **Secrets**: Vault 1.15
- **Email Dev**: MailHog
- **Containers**: Docker + Docker Compose
- **Monorepo**: pnpm workspaces + Turborepo

## 📝 Como Contribuir com a Documentação

### Criando um ADR

Use o template:

```markdown
# ADR-XXX: Título da Decisão

## Status

Proposto | Aceito | Rejeitado | Obsoleto

## Contexto

Problema ou situação que levou à decisão...

## Decisão

O que foi decidido...

## Consequências

### Positivas

- Benefício 1
- Benefício 2

### Negativas

- Trade-off 1
- Trade-off 2

## Alternativas Consideradas

Outras opções que foram avaliadas...
```

### Atualizando Guias

1. Mantenha a formatação consistente
2. Use exemplos práticos
3. Adicione links internos
4. Atualize o índice deste README
5. Marque mudanças com ⭐ **Novo!**

## 🔗 Links Úteis

### Documentação Externa

- [NestJS](https://docs.nestjs.com/)
- [Prisma](https://www.prisma.io/docs)
- [Vitest](https://vitest.dev/)
- [Turborepo](https://turbo.build/repo/docs)
- [pnpm](https://pnpm.io/)
- [TypeScript](https://www.typescriptlang.org/docs/)

### Repositório

- [Issues](https://github.com/sekieroff/origami/issues)
- [Pull Requests](https://github.com/sekieroff/origami/pulls)
- [Discussions](https://github.com/sekieroff/origami/discussions)

## 📧 Suporte

Dúvidas sobre a documentação?

1. Procure nos documentos existentes
2. Verifique os [ADRs](./decisions/) para contexto
3. Consulte os guias de [setup](./setup/)
4. Abra uma issue no repositório

---

**Última atualização**: 13 de Fevereiro de 2026  
**Mantido por**: Time Origami
