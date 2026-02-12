# ADR-003: NATS para Comunicação Event-Driven

## Status

Aceito

## Contexto

Os microsserviços precisam de um mecanismo de comunicação assíncrono e desacoplado para eventos de domínio.

## Decisão

NATS como message broker para comunicação event-driven via request/reply e publish/subscribe.

## Consequências

### Positivas

- Latência ultra-baixa (<1ms)
- Simplicidade operacional (single binary)
- Suporte nativo a queue groups para load-balancing
- Integração direta com NestJS Microservices

### Negativas

- Sem persistência nativa (requer JetStream para garantias)
- Menor ecossistema que RabbitMQ/Kafka
