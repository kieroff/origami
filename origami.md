# ORIGAMI — Análise Arquitetural e Plano de Organização

> Documento gerado a partir de análise completa do repositório em **2026-02-11**.
> Branch analisada: `develop`.

---

## Sumário

1. [Análise do Projeto e Boilerplate](#1-análise-do-projeto-e-boilerplate)
2. [Organização de Dependências e Diretórios](#2-organização-de-dependências-e-diretórios)
3. [Levantamento de Necessidades do Projeto](#3-levantamento-de-necessidades-do-projeto)
4. [Plano de Ação Sequencial](#4-plano-de-ação-sequencial)

---

## 1. Análise do Projeto e Boilerplate

### 1.1 Estado Atual

O projeto **Origami** está em estágio de esqueleto/MVP inicial. Possui uma estrutura de monorepo (Turborepo + pnpm workspaces) com:

- **1 aplicação NestJS** (`apps/api`) que funciona como API monolítica com autenticação, CRUD de usuários e infraestrutura de fila/cache
- **1 aplicação Next.js** (`apps/web`) com apenas boilerplate do `create-turbo`
- **6 pacotes compartilhados** (`packages/*`) com variados graus de maturidade
- **Infraestrutura Docker** com PostgreSQL, Redis, Vault, MailHog, Envoy e stack de monitoramento
- **Terraform** com 6 módulos AWS (EKS, RDS, ElastiCache, DNS, etc.)

O projeto **não implementa nenhuma funcionalidade de encurtador de URLs**. Todo o código existente é de um sistema genérico de gestão de usuários com autenticação JWT/RBAC, herdado de um projeto anterior chamado **Harpia/Evania**.

### 1.2 Responsabilidades por Camada

| Camada         | Localização               | Responsabilidade Atual                                      |
| -------------- | ------------------------- | ----------------------------------------------------------- |
| API Gateway    | `apps/api`                | Auth (login/refresh/logout), CRUD de usuários, health check |
| Frontend       | `apps/web`                | Boilerplate Next.js sem funcionalidade                      |
| Auth Library   | `packages/auth`           | JWT RS256, sessões Redis, guards RBAC, decorators           |
| Event Bus      | `packages/event-bus`      | Wrapper NATS mínimo (connect/publish/subscribe)             |
| tRPC Contracts | `packages/trpc-contracts` | Schemas Zod para contratos (user, auth)                     |
| UI Components  | `packages/ui`             | 3 componentes boilerplate (`Button`, `Card`, `Code`)        |
| Observability  | `packages/observability`  | Setup OpenTelemetry com auto-instrumentation                |
| Infra          | `infra/`                  | Docker Compose, Envoy, Terraform, monitoring                |

### 1.3 Pontos Positivos

1. **Autenticação robusta em `@origami/auth`** — Token pair RS256, rotação de refresh tokens, sessões Redis com enforcement de max sessions, blacklist de tokens revogados, export JWKS. Código funcional e bem estruturado.

2. **Estrutura modular NestJS** — Separação clara Controller → Service → Repository no módulo de usuários. Guards globais (JWT + RBAC + Scopes + Rate limiting) aplicados corretamente via `APP_GUARD`.

3. **Infraestrutura Docker completa** — PostgreSQL 16, Redis 7 com config customizada, health checks em todos os serviços, volumes persistentes, rede isolada.

4. **Middleware de observability** — Request ID propagation, logs estruturados via Pino com redação de headers sensíveis.

5. **ADRs documentados** — Decisões arquiteturais registradas (monorepo, NestJS, NATS, JWT+RBAC).

6. **Commitlint + Husky** — Governança de commits convencionais configurada.

### 1.4 Pontos Problemáticos

#### 1.4.1 Erros Críticos (Impedem Execução)

| #   | Problema                                                                                                                                                              | Impacto                                                   |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| C1  | **Schema Prisma vazio** — `schema.prisma` não tem nenhum model definido. Todo o código assume `prisma.user`, que não existe.                                          | Build e runtime falham                                    |
| C2  | **Imports `@harpia/*` quebrados** — O código importa `@harpia/auth` e `@harpia/trpc-contracts`, mas os pacotes se chamam `@origami/auth` e `@origami/trpc-contracts`. | Compilação falha                                          |
| C3  | **Senha Redis inconsistente** — `redis.conf` define `requirepass evania@2025!`, docker-compose passa `REDIS_PASSWORD: origami@2025!`.                                 | Redis rejeita conexões                                    |
| C4  | **`health-check.sh` procura containers errados** — Script referencia `evania-postgres`, `evania-redis`, etc., mas containers são `origami-*`.                         | Script sempre falha; `pnpm dev` falha porque depende dele |
| C5  | **Seed incompatível** — `seed.ts` usa campo `name` que não existe no model. Senha literal `'hashed_password_here'`.                                                   | Seed falha                                                |
| C6  | **`auth-server` sem Dockerfile** — docker-compose referencia `services/auth-server/Dockerfile` mas o diretório `services/` não existe.                                | Container não builda                                      |
| C7  | **`Role.DEFAULT` inexistente** — `users.schema.ts` usa `Role.DEFAULT` mas o enum define apenas `ADMIN, MANAGER, USER, VIEWER`.                                        | Compilação falha                                          |

#### 1.4.2 Código Morto

| #   | Artefato                                       | Descrição                                                           |
| --- | ---------------------------------------------- | ------------------------------------------------------------------- |
| D1  | `config/exceptions.ts`                         | `AllExceptionsFilter` nunca registrado                              |
| D2  | `config/interceptor.request.ts`                | `RequestMethodPathInterceptor` nunca registrado                     |
| D3  | `config/interceptor.response.ts`               | `ResponseFormatInterceptor` nunca registrado                        |
| D4  | `config/zod.validation.pipe.ts`                | `ZodValidationPipe` nunca registrado; `ZodSchemasMap` é `{}`        |
| D5  | `trpc.ts` + `user.router.ts`                   | tRPC inicializado mas nunca montado no Express/NestJS               |
| D6  | `core/users/entities/user.entity.ts`           | Entidade manual nunca importada; código usa tipo do Prisma Client   |
| D7  | `guards/`, `interceptors/`, `shared/`, `trpc/` | Diretórios vazios com `.gitkeep`                                    |
| D8  | `QueueModule`                                  | Importado globalmente mas sem nenhum job ou worker definido         |
| D9  | `@origami/observability-tracing`               | Pacote existe mas nenhum app o importa                              |
| D10 | `@origami/event-bus`                           | Pacote existe mas nenhum app o usa; NATS não está no docker-compose |

#### 1.4.3 Inconsistências e Acoplamentos

| #   | Problema                                         | Detalhe                                                                                                                                    |
| --- | ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------ |
| I1  | **4 namespaces coexistindo**                     | `@origami` (package.json), `@repo` (UI, eslint, tsconfig), `@harpia` (código interno, constantes, headers), `evania` (scripts, redis.conf) |
| I2  | **Branding misto**                               | `main.ts` diz "Harpia API", containers misturam `origami-*` e `harpia-*`                                                                   |
| I3  | **Swagger sem setup**                            | DTOs usam `@ApiProperty` mas Swagger não é configurado no `main.ts`                                                                        |
| I4  | **`console.log` em services**                    | `PrismaService` e `RedisService` usam `console.log` em vez do Logger Pino                                                                  |
| I5  | **Validação duplicada**                          | `UsersController.create()` verifica duplicatas E `UsersService.create()` também                                                            |
| I6  | **`UsersController.delete` semântica invertida** | Parâmetro `softDelete` com lógica booleana invertida                                                                                       |
| I7  | **`created_by` hardcoded**                       | `UsersService` usa `'system'` ao invés do usuário autenticado                                                                              |
| I8  | **JWT dupla validação**                          | Envoy valida JWT na borda E os guards do NestJS revalidam                                                                                  |
| I9  | **Rede monitoring isolada**                      | `origami-monitoring` não conecta à `origami_net` — métricas não chegam                                                                     |
| I10 | **TokenResponse duplicado**                      | Definido em `@origami/auth` e `@origami/trpc-contracts` com tipos divergentes                                                              |
| I11 | **`@nestjs/jwt` desnecessário**                  | `@origami/auth` tem como dependência mas usa `jose` diretamente                                                                            |
| I12 | **`pnpm-workspace.yaml` lista `services/*`**     | Diretório não existe no repositório                                                                                                        |

### 1.5 Decisões que Exigem Validação Futura

| Decisão                        | Risco                                                                   | Recomendação                                                                   |
| ------------------------------ | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| **NestJS para Management API** | Overhead de abstração para API simples de CRUD de links                 | Validar se a complexidade do NestJS se justifica; Fastify puro seria mais leve |
| **tRPC entre web e API**       | Acoplamento forte; exige manter contratos Zod sincronizados             | Decidir se usar REST puro ou tRPC — não manter ambos                           |
| **NATS como event bus**        | Complexidade operacional para fase 1 que não tem comunicação assíncrona | Adiar para quando houver pelo menos 2 serviços independentes                   |
| **Envoy como API gateway**     | Over-engineering para projeto que roda em single-node                   | Considerar Caddy ou Traefik como alternativas mais simples                     |
| **Terraform com EKS**          | Custo e complexidade para MVP                                           | VPS com Docker Compose é suficiente até validar product-market fit             |
| **Vault para secrets**         | Complexidade operacional                                                | `.env` local + secrets manager do cloud provider em produção                   |
| **tRPC + REST coexistindo**    | Duplicação de contratos e validação                                     | Eleger um paradigma e remover o outro                                          |

---

## 2. Organização de Dependências e Diretórios

### 2.1 Diagnóstico da Estrutura Atual

A estrutura atual mistura três origens distintas:

1. **Template `create-turbo`** — Gerou `packages/ui`, `packages/eslint-config`, `packages/typescript-config` com namespace `@repo`
2. **Projeto anterior "Harpia"** — Trouxe auth, guards, event-bus, observability, users module, infra Envoy/Terraform
3. **Projeto "Origami"** — Renomeou parcialmente os `package.json` mas não atualizou código interno, constantes, scripts ou configurações

O resultado é um boilerplate incoerente que **não implementa a funcionalidade core** (encurtador de URLs).

### 2.2 Estrutura de Diretórios Proposta

```
origami/
├── apps/
│   ├── management-api/          # NestJS — CRUD de links, auth, gestão
│   │   ├── prisma/
│   │   │   ├── schema.prisma
│   │   │   ├── migrations/
│   │   │   └── seed.ts
│   │   ├── src/
│   │   │   ├── main.ts
│   │   │   ├── app.module.ts
│   │   │   ├── config/
│   │   │   │   ├── app.config.ts
│   │   │   │   └── request-id.middleware.ts
│   │   │   ├── links/           # Domínio principal
│   │   │   │   ├── links.module.ts
│   │   │   │   ├── links.controller.ts
│   │   │   │   ├── links.service.ts
│   │   │   │   ├── links.repository.ts
│   │   │   │   └── dto/
│   │   │   ├── auth/
│   │   │   ├── prisma/
│   │   │   ├── redis/
│   │   │   └── health/
│   │   ├── package.json
│   │   ├── tsconfig.json
│   │   └── Dockerfile
│   │
│   ├── redirect-service/        # Fastify — resolve slug e redireciona
│   │   ├── src/
│   │   │   ├── server.ts
│   │   │   ├── redirect.handler.ts
│   │   │   ├── cache.ts
│   │   │   └── health.ts
│   │   ├── package.json
│   │   ├── tsconfig.json
│   │   └── Dockerfile
│   │
│   └── web/                     # Next.js — dashboard de gestão
│       ├── src/
│       ├── package.json
│       └── tsconfig.json
│
├── packages/
│   ├── shared-types/            # Tipos, enums e constantes compartilhados
│   │   ├── src/
│   │   │   ├── index.ts
│   │   │   ├── link.types.ts
│   │   │   └── constants.ts
│   │   ├── package.json
│   │   └── tsconfig.json
│   │
│   ├── shared-config/           # TSConfig, ESLint configs
│   │   ├── tsconfig/
│   │   │   ├── base.json
│   │   │   └── nextjs.json
│   │   ├── eslint/
│   │   │   ├── base.js
│   │   │   └── next.js
│   │   └── package.json
│   │
│   └── auth/                    # (manter) — lib de auth se houver necessidade futura
│       ├── src/
│       └── package.json
│
├── infra/
│   ├── docker/
│   │   ├── docker-compose.yml          # PostgreSQL + Redis
│   │   └── docker-compose.monitoring.yml  # (opcional) Prometheus + Grafana
│   ├── envoy/                           # (fase 2) load balancing
│   ├── terraform/                       # (fase 3) cloud deploy
│   └── scripts/
│       ├── health-check.sh
│       └── seed-dev.sh
│
├── docs/
│   ├── architecture/
│   ├── decisions/
│   └── setup/
│
├── turbo.json
├── package.json
├── pnpm-workspace.yaml
└── tsconfig.base.json
```

### 2.3 Justificativas Técnicas

#### 2.3.1 Monorepo vs Multirepo

**Manter monorepo**. Justificativa:

- `management-api` e `redirect-service` compartilham tipos (ShortLink) e possivelmente lógica de cache
- Frontend consome API do mesmo domínio
- Turborepo já está configurado e oferece cache + builds paralelos
- Times de 1-5 pessoas não precisam de isolation boundaries de multirepo
- Deploy independente é possível via Dockerfiles separados e pipeline por app

#### 2.3.2 Separação `management-api` vs `redirect-service`

O documento de contexto define: **"Redirect não passa pelo Core API"**. Isto exige dois entrypoints distintos:

- `management-api` (NestJS) — operações de escrita, autenticação, gestão. Aceita a latência do framework.
- `redirect-service` (Fastify puro) — operações de leitura crítica. Latência mínima. Sem middleware desnecessário.

Compartilham apenas `packages/shared-types` para a definição do `ShortLink`.

#### 2.3.3 Estratégia de Versionamento

| Artefato                        | Estratégia                                                          |
| ------------------------------- | ------------------------------------------------------------------- |
| Pacotes internos (`packages/*`) | `workspace:*` — vinculados ao commit do monorepo, sem publicação    |
| Apps (`apps/*`)                 | Versionados pelo tag Git (ex: `management-api/v1.2.3`)              |
| Docker images                   | Tag = Git SHA curto ou semver (ex: `origami/management-api:abc123`) |
| API                             | Prefixo de rota `/api/v1` — versionamento de URL                    |

#### 2.3.4 Isolamento de Build e Deploy

Cada app tem seu `Dockerfile` e pode ser deployada independentemente:

```
turbo run build --filter=@origami/management-api
turbo run build --filter=@origami/redirect-service
turbo run build --filter=@origami/web
```

O `turbo.json` respeita `dependsOn: ["^build"]` para builds de pacotes compartilhados.

### 2.4 Dependências

#### 2.4.1 Essenciais

| Pacote                                      | Justificativa                                      |
| ------------------------------------------- | -------------------------------------------------- |
| `fastify`                                   | Redirect service — HTTP server de alta performance |
| `ioredis`                                   | Cache Redis — ambos os serviços                    |
| `@prisma/client` + `prisma`                 | ORM para PostgreSQL — management-api               |
| `@nestjs/core` + `@nestjs/platform-fastify` | Framework para management-api                      |
| `zod`                                       | Validação de input em ambos os serviços            |
| `pino` + `pino-http`                        | Logging estruturado                                |
| `helmet`                                    | Headers de segurança                               |
| `dotenv`                                    | Configuração de ambiente                           |

#### 2.4.2 Opcionais (avaliar por fase)

| Pacote              | Quando | Justificativa                                                      |
| ------------------- | ------ | ------------------------------------------------------------------ |
| `bullmq`            | Fase 2 | Fila para processamento assíncrono (expiração batch, estatísticas) |
| `@nestjs/throttler` | Fase 1 | Rate limiting na management-api (até ter rate limit no edge)       |
| `jose`              | Fase 2 | JWT parsing sem auth completa (links privados)                     |
| `@opentelemetry/*`  | Fase 2 | Traces e métricas quando houver 2+ serviços                        |
| `next`              | Fase 2 | Dashboard web — após API estável                                   |

#### 2.4.3 Remover / Evitar

| Pacote                        | Motivo                                                                                       |
| ----------------------------- | -------------------------------------------------------------------------------------------- |
| `@nestjs/platform-express`    | Trocar por `@nestjs/platform-fastify` para alinhamento com redirect-service                  |
| `@trpc/server`                | Decidir: ou tRPC ou REST. Não manter ambos. Para encurtador de URLs, REST é suficiente       |
| `nats` / `@origami/event-bus` | Não há necessidade de event bus na fase 1. Um serviço não precisa de mensageria              |
| `bcrypt`                      | Substituir por `argon2` (mais seguro, resistente a GPU attacks) ou delegar para auth externo |
| `cookie-parser`               | Desnecessário se a API é stateless com JWT                                                   |
| `hashicorp/vault`             | Substituir por `.env` local + secrets manager do cloud em produção                           |
| `@nestjs/jwt`                 | Redundante com `jose` já sendo usado no `@origami/auth`                                      |
| `reflect-metadata`            | Já incluído pelo NestJS core; não precisa ser dependência explícita                          |

---

## 3. Levantamento de Necessidades do Projeto

### 3.1 Arquitetura e Modularização

- [ ] Renomear `apps/api` para `apps/management-api`
- [ ] Criar `apps/redirect-service` (Fastify)
- [ ] Unificar namespace para `@origami` em todos os pacotes e código
- [ ] Eliminar código morto (tRPC, interceptors não registrados, diretórios DDD vazios)
- [ ] Substituir `packages/ui`, `packages/eslint-config`, `packages/typescript-config` de `@repo` para `@origami`
- [ ] Criar `packages/shared-types` com tipos e constantes do domínio (ShortLink, Slug, etc.)
- [ ] Remover `packages/event-bus` (sem uso na fase 1)
- [ ] Mover validação para Zod uniforme (remover decorators Swagger ou configurar Swagger)
- [ ] Definir e documentar modelo Prisma `ShortLink`
- [ ] Remover `pnpm-workspace.yaml` entry `services/*` (diretório inexistente)

### 3.2 Segurança

- [ ] Autenticação: decidir entre auth local (simplificado) ou auth server externo
- [ ] Remover auth-server do docker-compose (Dockerfile inexistente)
- [ ] Rate limiting: implementar no redirect-service (por IP, via Redis)
- [ ] Rate limiting: manter `@nestjs/throttler` na management-api
- [ ] CORS: configurar origens permitidas por ambiente
- [ ] Headers de segurança: `helmet` em ambos os serviços
- [ ] Sanitização de `targetUrl` (prevenir open redirect, XSS via URL)
- [ ] Validação de slug (charset, tamanho, reservados)
- [ ] API Keys para acesso programático (fase 2)
- [ ] Secrets: remover Vault do compose local; usar `.env` + CI secrets
- [ ] Corrigir senha Redis (`redis.conf` vs `docker-compose.yml`)

### 3.3 Comunicação Síncrona e Assíncrona

- [ ] REST: management-api expõe `POST/GET/PATCH/DELETE /api/v1/links`
- [ ] HTTP Redirect: redirect-service expõe `GET /:slug` com 301/302
- [ ] Health checks: ambos os serviços expõem `GET /health`
- [ ] Cache invalidation: quando management-api altera um link, invalidar cache Redis
- [ ] Comunicação entre serviços: **não necessária na fase 1** — ambos lêem do mesmo Redis/PostgreSQL
- [ ] Mensageria assíncrona: adiar NATS para quando houver processamento desacoplado real

### 3.4 Observabilidade

- [ ] Logging: Pino com formato JSON em produção, pretty em dev
- [ ] Request ID: propagação via `X-Request-Id` header
- [ ] Métricas: hit count por slug, latência do redirect, cache hit ratio
- [ ] Health checks: verificar PostgreSQL e Redis connectivity
- [ ] Tracing: adiar OpenTelemetry para fase 2 (quando houver 2+ serviços)
- [ ] Alerting: adiar para fase de produção
- [ ] Corrigir rede do monitoring stack (conectar à `origami_net`)

### 3.5 Escalabilidade e Resiliência

- [ ] Redirect-service: stateless, horizontalmente escalável
- [ ] Redis: cache com TTL baseado em expiração do link
- [ ] Fallback: redirect-service consulta PostgreSQL se Redis miss
- [ ] Connection pooling: configurar PgBouncer ou Prisma connection pool
- [ ] Graceful shutdown: ambos os serviços devem fechar conexões ordeidamente
- [ ] Circuit breaker: redirect-service deve funcionar sem Redis (fallback direto ao DB)

### 3.6 Governança e Ciclo de Vida dos Dados

- [ ] Modelagem: `ShortLink` com campos `id`, `slug`, `targetUrl`, `expiresAt`, `isActive`, `hits`, `createdAt`, `updatedAt`
- [ ] Expiração: job para limpar links expirados (batch, cron ou BullMQ)
- [ ] Soft delete: `isActive = false` para desativação manual
- [ ] Backup: PostgreSQL backup automatizado (script já existe em `infra/backup/`)
- [ ] Migrations: Prisma Migrate com histórico versionado no Git
- [ ] Seeds: dados iniciais para desenvolvimento local

### 3.7 Versionamento de APIs

- [ ] Prefixo `/api/v1` para management-api
- [ ] Redirect-service não tem versionamento (path é `/:slug`)
- [ ] Changelog documentado em releases do GitHub
- [ ] Deprecação de endpoints com header `Deprecation`

### 3.8 Ambientes

- [ ] **local**: Docker Compose com PostgreSQL + Redis
- [ ] **staging**: mesma stack, deploy automatizado via CI
- [ ] **production**: cloud provider com managed PostgreSQL e Redis
- [ ] `.env.example` com todas as variáveis documentadas
- [ ] Variáveis por ambiente: `DATABASE_URL`, `REDIS_URL`, `PORT`, `NODE_ENV`, `CORS_ORIGIN`, `JWT_SECRET`

### 3.9 CI/CD

- [ ] GitHub Actions: lint + type-check + test + build em PRs
- [ ] Build Docker images com tag do Git SHA
- [ ] Deploy automático para staging em merge na `main`
- [ ] Deploy manual para produção com aprovação
- [ ] Cache de `node_modules` e Turborepo no CI
- [ ] Prisma migrate como step do deploy

### 3.10 Custos e Eficiência Operacional

- [ ] Fase 1: VPS single-node com Docker Compose (custo ~$10-20/mês)
- [ ] Adiar EKS/Terraform até validar tração (custo Kubernetes mínimo ~$73/mês na AWS)
- [ ] Monitoramento: Prometheus + Grafana auto-hospedados (custo zero)
- [ ] Considerar Railway, Fly.io ou Render para deploy simplificado no MVP
- [ ] Redis: instância compartilhada entre redirect e management; separar apenas sob carga

---

## 4. Plano de Ação Sequencial

### Fase 0 — Limpeza e Consolidação (pré-requisito)

#### Passo 0.1 — Unificar Naming

**Objetivo**: Eliminar ambiguidade de identidade do projeto.

**Ações**:

1. Substituir todas as referências a `@harpia` por `@origami` no código-fonte, constantes, metadata keys, headers e comentários
2. Substituir todas as referências a `evania` por `origami` em scripts, configs e documentação
3. Renomear pacotes `@repo/*` para `@origami/*` (`ui`, `eslint-config`, `typescript-config`)
4. Atualizar todos os imports nos apps que referenciam os pacotes renomeados
5. Atualizar containers Docker: padronizar para `origami-*`
6. Atualizar `main.ts` e `app.service.ts` para dizer "Origami API"

**Resultado esperado**: Grep por `harpia|evania|@repo/` retorna zero resultados.

#### Passo 0.2 — Corrigir Erros Críticos

**Objetivo**: Projeto compila e executa localmente.

**Ações**:

1. Corrigir `redis.conf`: `requirepass origami@2025!`
2. Corrigir `health-check.sh`: referenciar `origami-*` containers
3. Remover `auth-server` do `docker-compose.yml` (Dockerfile inexistente)
4. Corrigir `Role.DEFAULT` → `Role.USER` em `users.schema.ts`
5. Corrigir `seed.ts`: alinhar campos com modelo Prisma, usar hash real
6. Remover lista `services/*` de `pnpm-workspace.yaml` (ou criar o diretório quando necessário)

**Resultado esperado**: `docker-compose up -d` sobe sem erros. `pnpm dev` no api compila.

#### Passo 0.3 — Remover Código Morto

**Objetivo**: Codebase enxuta sem artefatos não utilizados.

**Ações**:

1. Remover `src/trpc.ts` e `src/user.router.ts`
2. Remover `src/trpc/` (diretório vazio)
3. Remover `src/config/exceptions.ts` (não registrado)
4. Remover `src/config/interceptor.request.ts` (não registrado)
5. Remover `src/config/interceptor.response.ts` (não registrado)
6. Remover `src/config/zod.validation.pipe.ts` e `src/core/common/zod.schemas.map.ts`
7. Remover `src/core/users/entities/user.entity.ts` (não usado)
8. Remover diretórios vazios: `src/guards/`, `src/interceptors/`, `src/shared/` (toda a estrutura DDD)
9. Remover ou mover `packages/event-bus/` para branch separada (sem uso na fase 1)
10. Remover `packages/trpc-contracts/` (se decisão for por REST puro)
11. Remover `@trpc/server` das dependências de `apps/api`
12. Remover `@nestjs/jwt` de `packages/auth` (usa `jose`)

**Resultado esperado**: Nenhum import apontando para código inexistente. Zero diretórios vazios.

---

### Fase 1 — Implementação Core (Encurtador de URLs)

#### Passo 1.1 — Modelagem de Dados

**Objetivo**: Schema Prisma funcional com model `ShortLink`.

**Ações**:

1. Definir model `ShortLink` no `schema.prisma`:

   ```prisma
   model ShortLink {
     id        String    @id @default(uuid())
     slug      String    @unique
     targetUrl String    @map("target_url")
     expiresAt DateTime? @map("expires_at")
     isActive  Boolean   @default(true) @map("is_active")
     hits      Int       @default(0)
     createdAt DateTime  @default(now()) @map("created_at")
     updatedAt DateTime  @updatedAt @map("updated_at")

     @@map("short_links")
     @@index([slug])
     @@index([isActive, expiresAt])
   }
   ```

2. Executar `prisma migrate dev --name init-short-links`
3. Criar seed com links de exemplo
4. Decidir se mantém model `User` (necessário para auth, mas pode ser fase 2)

**Resultado esperado**: `prisma db push` cria tabela. `prisma studio` mostra dados de seed.

#### Passo 1.2 — Links Module (Management API)

**Objetivo**: CRUD completo de links encurtados.

**Ações**:

1. Criar `src/links/links.module.ts`
2. Criar `src/links/links.controller.ts` com endpoints:
   - `POST /api/v1/links` — criar link encurtado
   - `GET /api/v1/links/:id` — detalhes do link
   - `GET /api/v1/links` — listar links (com paginação)
   - `PATCH /api/v1/links/:id` — atualizar (targetUrl, isActive, expiresAt)
   - `DELETE /api/v1/links/:id` — desativar link
3. Criar `src/links/links.service.ts` com lógica:
   - Geração de slug aleatório (nanoid, 6-8 chars)
   - Validação de URL alvo (URL válida, sem redirect loops)
   - Slug customizado (verificar unicidade)
   - Invalidação de cache Redis ao alterar/desativar link
4. Criar `src/links/links.repository.ts` com acesso ao Prisma
5. Criar `src/links/dto/` com schemas Zod para create, update, response
6. Registrar `LinksModule` no `AppModule`

**Resultado esperado**: CRUD funcional testável via `curl`/Insomnia.

#### Passo 1.3 — Redirect Service (Fastify)

**Objetivo**: Serviço dedicado de redirect com latência mínima.

**Ações**:

1. Criar `apps/redirect-service/` com bootstrap Fastify
2. Implementar handler `GET /:slug`:
   ```
   Redis.get(slug) → hit → redirect 301
                    → miss → DB query → cache → redirect 301
                    → not found → 404
   ```
3. Validar expiração (`expiresAt` e `isActive`)
4. Incrementar hit counter (fire-and-forget via Redis INCR + sync periódico ao DB)
5. Health check `GET /health` verificando Redis e PostgreSQL
6. Configurar Dockerfile para build standalone
7. Adicionar ao `pnpm-workspace.yaml`

**Resultado esperado**: `GET http://localhost:3001/abc123` redireciona em < 10ms quando cache hit.

#### Passo 1.4 — Cache Strategy

**Objetivo**: Redis como hot cache para redirects.

**Ações**:

1. Na criação de link: setar `redis.set(slug, targetUrl, 'EX', ttl)`
2. TTL calculado a partir de `expiresAt` (ou TTL padrão de 24h se sem expiração)
3. Na atualização/desativação: `redis.del(slug)`
4. Formato do cache: JSON com `{ targetUrl, expiresAt, isActive }` para validação local
5. Documentar estratégia de invalidação

**Resultado esperado**: Cache hit ratio > 90% em cenário estável.

#### Passo 1.5 — Docker Compose Integrado

**Objetivo**: Todos os serviços rodando localmente com um comando.

**Ações**:

1. Simplificar `docker-compose.yml`: apenas PostgreSQL e Redis
2. Remover Vault, MailHog, auth-server do compose principal
3. Criar `.env.example` com todas as variáveis
4. Atualizar `health-check.sh`
5. Testar: `docker-compose up -d && pnpm dev` funciona end-to-end

**Resultado esperado**: `pnpm infra:up && pnpm dev` sobe tudo. Health check passa.

---

### Fase 2 — Robustez e Features Avançadas

#### Passo 2.1 — Autenticação Simplificada

**Objetivo**: Proteger endpoints de gestão.

**Ações**:

1. Simplificar auth: JWT com secret simétrico (HS256) para MVP
2. Endpoints de login e registro básicos
3. Guard `@Public()` para rotas abertas
4. Redirect-service **não tem auth** (path público por natureza)

**Resultado esperado**: CRUD de links exige token válido. Redirect é público.

#### Passo 2.2 — Rate Limiting

**Objetivo**: Proteger contra abuso.

**Ações**:

1. Rate limit no redirect-service: por IP via Redis (sliding window)
2. Rate limit na management-api: via `@nestjs/throttler`
3. Headers `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset`

**Resultado esperado**: IP abusivo recebe 429 após exceder limite.

#### Passo 2.3 — Estatísticas de Acesso

**Objetivo**: Métricas de uso por link.

**Ações**:

1. Sync de hit counters do Redis para PostgreSQL (BullMQ job periódico)
2. Endpoint `GET /api/v1/links/:id/stats` com contagem de hits, último acesso
3. (Futuro) DuckDB para analytics OLAP

**Resultado esperado**: Dashboard mostra hits por link.

#### Passo 2.4 — Frontend Web

**Objetivo**: Dashboard Next.js funcional.

**Ações**:

1. Página de login
2. Dashboard com lista de links
3. Formulário de criação/edição
4. Visualização de stats

**Resultado esperado**: Usuário gerencia links via interface web.

#### Passo 2.5 — Observabilidade

**Objetivo**: Visibilidade operacional.

**Ações**:

1. Integrar `@origami/observability-tracing` em ambos os serviços
2. Corrigir rede do monitoring stack
3. Dashboard Grafana: redirect latency, cache hit ratio, error rate
4. Alertas básicos: error rate > 5%, latência p99 > 100ms

**Resultado esperado**: Grafana mostra métricas operacionais em tempo real.

---

### Fase 3 — Produção

#### Passo 3.1 — CI/CD

**Objetivo**: Pipeline automatizado.

**Ações**:

1. GitHub Actions: PR → lint + type-check + test + build
2. Merge na `main` → build Docker images + push para registry
3. Deploy staging automático
4. Deploy produção com aprovação manual
5. Prisma migrate como step do pipeline

**Resultado esperado**: Merge → deploy em staging em < 5 minutos.

#### Passo 3.2 — Deploy Inicial

**Objetivo**: Aplicação acessível publicamente.

**Ações**:

1. Escolher provider (Railway, Fly.io ou VPS com Docker)
2. Managed PostgreSQL e Redis
3. DNS: domínio curto para redirects (ex: `ori.ga`)
4. TLS via Let's Encrypt ou provider managed
5. Envoy ou Caddy como reverse proxy (se VPS)

**Resultado esperado**: `https://ori.ga/abc123` redireciona. `https://app.origami.dev` gerencia links.

#### Passo 3.3 — Hardening

**Objetivo**: Produção segura e resiliente.

**Ações**:

1. Secrets via provider secrets manager (não `.env`)
2. Logs centralizados (Loki ou CloudWatch)
3. Backup automatizado do PostgreSQL
4. Graceful shutdown com draining de conexões
5. Monitoring e alerting em produção

**Resultado esperado**: Aplicação roda com zero-downtime restart e recovery automatizado.

#### Passo 3.4 — Infraestrutura como Código (Opcional)

**Objetivo**: Deploy reprodutível.

**Ações**:

1. Consolidar Terraform: remover módulos desnecessários (EKS)
2. Módulos: VPC, managed DB, managed Redis, compute (ECS ou EC2)
3. Renomear todas as referências de `harpia` para `origami`
4. Testar deploy completo via `terraform apply`

**Resultado esperado**: `terraform apply` provisiona infraestrutura completa.

---

## Apêndice A — Mapeamento de Riscos

| Risco                                    | Probabilidade | Impacto | Mitigação                                                                          |
| ---------------------------------------- | :-----------: | :-----: | ---------------------------------------------------------------------------------- |
| Renomeação incompleta gera import errors |     Alta      |  Alto   | Grep automatizado + CI com build check                                             |
| Redis single-point-of-failure            |     Média     |  Alto   | Fallback para PostgreSQL no redirect-service                                       |
| Slug collision em alta escala            |     Baixa     |  Médio  | nanoid com 8+ chars = 2.8T combinações; retry em caso de colisão                   |
| Open redirect via targetUrl maliciosa    |     Média     |  Alto   | Validação de URL: whitelist de protocolos (http/https), blacklist de IPs internos  |
| Cache stale após atualização de link     |     Média     |  Médio  | Invalidação explícita no management-api + TTL curto                                |
| Over-engineering prematuro               |     Alta      |  Médio  | Seguir plano de fases; não implementar NATS, EKS, Envoy até haver necessidade real |

## Apêndice B — Decisões Arquiteturais Consolidadas

| #   | Decisão                         | Justificativa                                                                                                 |
| --- | ------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| D1  | **Redirect separado do NestJS** | Latência mínima; Fastify atende 5-10x mais req/s sem middleware NestJS                                        |
| D2  | **REST para management-api**    | API simples de CRUD; tRPC é over-engineering para o escopo                                                    |
| D3  | **Cache-first no redirect**     | Redis GET é ~0.1ms; elimina 90%+ das queries ao PostgreSQL                                                    |
| D4  | **Monorepo com Turborepo**      | Compartilhamento de tipos; builds paralelos; complexidade gerenciável para equipe pequena                     |
| D5  | **Adiar NATS/event-bus**        | Sem comunicação assíncrona na fase 1; 2 serviços lêem do mesmo banco                                          |
| D6  | **Adiar Kubernetes/Terraform**  | Docker Compose em VPS custa 10x menos e opera 10x mais simples para MVP                                       |
| D7  | **Zod para validação**          | Já presente no stack; infere tipos TypeScript; sem dependência de class-validator                             |
| D8  | **JWT HS256 para MVP**          | RS256 é necessário apenas para multi-issuer ou verificação sem secret; HS256 é suficiente para app monolítica |
| D9  | **Hits via Redis INCR**         | Não faz write no PostgreSQL a cada request; sync periódico via job                                            |
| D10 | **Slug via nanoid**             | 6-8 chars, URL-safe, alta entropia, sem dependência UUID                                                      |

---

## Apêndice C — Registro de Execução

> Atualizado em **2026-02-11** após execução completa das Fases 0 e 1.

### Status Geral

| Fase                               |   Status   | Observações                                                                      |
| ---------------------------------- | :--------: | -------------------------------------------------------------------------------- |
| Fase 0.1 — Unificar Naming         |  ✅ DONE   | 39 arquivos atualizados (@harpia/@evania/@repo → @origami)                       |
| Fase 0.2 — Corrigir Erros Críticos |  ✅ DONE   | redis.conf, health-check.sh, auth-server removido, Role.DEFAULT → Role.USER      |
| Fase 0.3 — Remover Código Morto    |  ✅ DONE   | 15+ arquivos deletados (trpc, interceptors, filters, guards duplicados, shared/) |
| Fase 1.1 — Modelagem de Dados      |  ✅ DONE   | Models User + ShortLink no Prisma schema                                         |
| Fase 1.2 — Links Module            |  ✅ DONE   | Controller, Service, Repository, DTOs com Zod                                    |
| Fase 1.3 — Redirect Service        |  ✅ DONE   | Fastify app com cache-first redirect                                             |
| Fase 1.4 — Cache Strategy          |  ✅ DONE   | Redis cache no LinksService e RedirectHandler                                    |
| Fase 1.5 — Docker Compose          |  ✅ DONE   | Simplificado para PostgreSQL + Redis. Build OK. Server rodando.                  |
| Fase 2 — Robustez                  | ⬜ PENDING | Auth simplificação, rate limiting, stats, frontend                               |
| Fase 3 — Produção                  | ⬜ PENDING | CI/CD, deploy, hardening                                                         |

### Correções Adicionais (durante execução)

| Problema                                                             | Solução                                                   |
| -------------------------------------------------------------------- | --------------------------------------------------------- |
| `users.schema.ts` com syntax error (`}); = z.object({`)              | Adicionado `export const UpdateUserSchema`                |
| DTOs usavam `@nestjs/swagger` (não instalado)                        | Removidos decoradores Swagger, classes plain              |
| `date-fns` usado mas não instalado                                   | Substituído por `Date.toISOString()` nativo               |
| Enums com lixo de projeto anterior (Canon, Highlight, TextDirection) | Limpos — apenas `Role` mantido                            |
| `@origami/auth` não buildado (importa de `dist/`)                    | Build via `tsc -p tsconfig.json`                          |
| Circular import `auth.service.ts ↔ auth.module.ts`                   | Constantes extraídas para `auth.constants.ts`             |
| `JwtAuthGuard` com `import type` para DI deps                        | Corrigido para `import` regular (metadados runtime)       |
| `cookieParser` import CJS incompatível com ESM                       | Corrigido para `import cookieParser from 'cookie-parser'` |
| Schema Prisma sem model `User` (necessário para auth)                | Adicionado model User com campos para auth/CRUD           |
| BOM encoding no `schema.prisma`                                      | Removido com `sed -i '1s/^\xef\xbb\xbf//'`                |

### Rotas Mapeadas (API rodando em porta 3001)

```
GET    /health                    → Health check (DB + Redis)
GET    /api/v1                    → App info
POST   /api/v1/auth/login         → Login
POST   /api/v1/auth/refresh       → Refresh token
POST   /api/v1/auth/logout        → Logout
GET    /api/v1/auth/me            → Current user
POST   /api/v1/users              → Create user
GET    /api/v1/users              → List users
GET    /api/v1/users/:id          → Get user
PATCH  /api/v1/users/:id          → Update user
DELETE /api/v1/users/:id          → Delete user
POST   /api/v1/users/activate/:id → Reactivate user
POST   /api/v1/links              → Create link
GET    /api/v1/links              → List links (paginado)
GET    /api/v1/links/:id          → Get link
PATCH  /api/v1/links/:id          → Update link
DELETE /api/v1/links/:id          → Delete link
```

### Teste de Validação

```bash
# 1. Subir infra
cd infra && docker compose up -d

# 2. Gerar Prisma Client e migrar
cd apps/api && npx prisma generate && npx prisma migrate dev --name init

# 3. Seed
npx ts-node prisma/seed.ts

# 4. Build e iniciar
npx nest build && node dist/src/main.js

# 5. Testar
curl http://localhost:3001/health
curl http://localhost:3001/api/v1/links
curl -X POST http://localhost:3001/api/v1/links -H "Content-Type: application/json" -d '{"targetUrl": "https://google.com"}'
```
