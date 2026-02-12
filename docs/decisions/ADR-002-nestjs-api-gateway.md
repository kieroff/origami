# ADR-002: NestJS como API Gateway

## Status

Aceito

## Contexto

Precisávamos de um framework para a API principal que suportasse módulos, DI, guards, interceptors e integração com Prisma.

## Decisão

NestJS 11 para a API e para os BFFs, com Prisma 6 como ORM.

## Consequências

### Positivas

- Arquitetura modular e testável via DI
- Ecossistema rico (guards, pipes, interceptors)
- Suporte nativo a microservices (NATS transport)
- TypeScript first-class

### Negativas

- Overhead de abstrações para endpoints simples
- Curva de aprendizado para decorators e DI
