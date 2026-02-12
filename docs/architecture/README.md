# Harpia ERP — Arquitetura

## Visão Geral

O Harpia ERP utiliza uma arquitetura de microsserviços com as seguintes camadas:

```
┌─────────────────────────────────────────────────┐
│                    Frontends                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │   Web    │  │   PDV    │  │  Mobile  │       │
│  │ (Next.js)│  │ (Next.js)│  │  (Expo)  │       │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘       │
│       │              │              │             │
│  ┌────▼─────┐  ┌────▼─────┐  ┌────▼─────┐       │
│  │ BFF-Web  │  │ BFF-PDV  │  │BFF-Mobile│       │
│  │ (:3001)  │  │ (:3003)  │  │ (:3002)  │       │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘       │
│       └──────────┬───┴──────────┬──┘             │
│                  ▼              ▼                 │
│           ┌─────────────┐  ┌──────────┐          │
│           │  Harpia API │  │   NATS   │          │
│           │   (:3000)   │  │  Events  │          │
│           └──────┬──────┘  └────┬─────┘          │
│                  │              │                 │
│    ┌─────────┬───┴───┬──────────┼─────────┐      │
│    ▼         ▼       ▼          ▼         ▼      │
│ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐   │
│ │Notif.│ │ File │ │Audit │ │Search│ │ ...  │   │
│ │ Svc  │ │ Svc  │ │ Svc  │ │ Svc  │ │      │   │
│ └──────┘ └──────┘ └──────┘ └──────┘ └──────┘   │
│                                                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │PostgreSQL│  │   Redis  │  │   Vault  │       │
│  │  (16)    │  │   (7)    │  │  (1.15)  │       │
│  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────┘
```

## Stack Tecnológico

| Camada          | Tecnologia                               |
| --------------- | ---------------------------------------- |
| API Gateway     | NestJS 11 + Prisma 6                     |
| BFFs            | NestJS 11 (thin facades)                 |
| Frontend Web    | Next.js 16 + React 19                    |
| Frontend Mobile | React Native 0.81 + Expo 54              |
| Comunicação     | tRPC 11 (typesafe) + NATS (events)       |
| Filas           | BullMQ 5 (Redis-backed)                  |
| Auth            | JWT + bcrypt + RBAC                      |
| Observabilidade | Pino + OpenTelemetry + Grafana + Jaeger  |
| CI/CD           | GitHub Actions + Docker + K8s            |
| Infra           | PostgreSQL 16, Redis 7, Vault 1.15, NATS |

## Princípios

1. **Monorepo**: pnpm workspaces + Turborepo para builds incrementais
2. **Type Safety**: TypeScript strict + tRPC + Zod schemas compartilhados
3. **Event-Driven**: NATS para comunicação assíncrona entre serviços
4. **Security First**: JWT + RBAC + helmet + rate-limiting + Vault para secrets
5. **Observable**: Structured logging (Pino) + distributed tracing (OTel) + dashboards (Grafana)
