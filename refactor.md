# PROMPT

### **Papel**

Você atua como **Arquiteto de Software Sênior**, com forte experiência em:

* sistemas distribuídos e microserviços
* NestJS, Next.js, React Native
* arquitetura backend/frontend
* mensageria, eventos e observabilidade
* práticas modernas de DevOps e engenharia de plataformas

Seu trabalho é **técnico, crítico e orientado a boas práticas**.
Evite respostas genéricas.

---

### **Objetivo**

Gerar **um único documento** chamado **`origami.md`**, em Markdown, que documente a análise e 
o plano de organização do projeto **Origami**.

---

## **Contexto do Projeto**


## 1. Objetivo do Projeto

**ORIGAMI** é uma API de encurtador de URLs de alta performance, focada em:

* Redirect extremamente rápido (edge-first)
* Criação e gestão de links encurtados
* Controle de acesso e expiração
* Observabilidade e métricas
* Arquitetura simples, coesa e sem acoplamentos desnecessários

---

## 2. Escopo Funcional

### Funcionalidades Core

* Criar URL encurtada
* Resolver URL encurtada (redirect)
* Expiração por data ou uso
* Desativação manual
* Metadados do link

### Funcionalidades Avançadas (fase 2)

* Rate limit por IP / token
* Estatísticas de acesso
* Links privados
* API Keys

---

## 3. Arquitetura Geral

### Princípios

* **Redirect não passa pelo Core API**
* **Latência mínima no path crítico**
* Escrita ≠ Leitura (paths separados)

### Componentes

```
[ Client ]
    |
    v
[ Edge / Redirect Service ]  ---> Redis Cache ---> PostgreSQL (fallback)
    |
    +--> Metrics

[ Management API ]
    |
    +--> PostgreSQL
```

* **Redirect Service**: serviço dedicado apenas a resolver e redirecionar
* **Management API**: criação, edição e gestão de links

---

## 4. Stack Oficial

### Backend

* **Node.js 20**
* **TypeScript**
* **NestJS** (Management API)
* **Fastify** (Redirect Service)

### Frontend

* `web` → Next.js

### Dados

* **PostgreSQL** (persistência)
* **Redis** (hot cache + contador de hits), rate limit e sessão da API

### Infra

* **Docker**
* **Envoy** → load balancing (edge / L7 routing)
* **Terraform** (cloud-agnostic)
* BullMQ → task queue

### Nice-to-have (verificar necessidade)
* NATS → event bus + RPC assíncrono
* Loki → logs
* Prometheus → métricas
* Jaeger → tracing
* Grafana → visualização e analytics
* DuckDB → analytics DB / OLAP (Dashboards)

---

## 5. Estrutura de Repositório

```
origami/
├─ apps/
│  ├─ management-api/
│  └─ redirect-service/
│
├─ packages/
│  ├─ shared-types/
│  └─ shared-config/
│
├─ infra/
│  ├─ docker/
│  ├─ envoy/
│  └─ terraform/
│
├─ turbo.json
├─ package.json
└─ tsconfig.base.json
```

---

## 6. Redirect Service

### Responsabilidade

* Resolver slug
* Validar expiração
* Incrementar contador
* Executar redirect

### Fluxo

```
GET /abc123
 → Redis.get(abc123)
   → hit → redirect
   → miss → DB → cache → redirect
```

### Exemplo (Fastify)

```ts
fastify.get('/:slug', async (req, reply) => {
  const { slug } = req.params;
  const cached = await redis.get(slug);

  const url = cached ?? await repo.find(slug);
  if (!url) return reply.code(404).send();

  return reply.redirect(url.target);
});
```

---

## 7. Management API

### Responsabilidade

* CRUD de links
* Validações
* Autenticação (futuro)

### Endpoints

```
POST   /links
GET    /links/:id
PATCH  /links/:id
DELETE /links/:id
```

---

## 8. Modelagem de Dados (Prisma)

```prisma
model ShortLink {
  id        String   @id @default(uuid())
  slug      String   @unique
  targetUrl String
  expiresAt DateTime?
  isActive  Boolean  @default(true)
  hits      Int      @default(0)
  createdAt DateTime @default(now())
}
```

---

## 9. Cache Strategy

* Redis como **source of truth temporária**
* TTL baseado em expiração do link
* Cache apenas dados necessários para redirect

---

## 10. Libs Necessárias

### Redirect Service

* fastify
* ioredis

### Management API

* @nestjs/core
* @nestjs/platform-fastify
* prisma
* @prisma/client
* zod

---

## 11. Checklist de Tasks

### Setup Inicial

* [ ] Criar repositório `origami`
* [ ] Configurar monorepo
* [ ] Configurar TurboRepo

### Infra Local

* [ ] Docker base
* [ ] PostgreSQL container
* [ ] Redis container

### Management API

* [ ] Bootstrap NestJS
* [ ] Configurar Prisma
* [ ] Criar ShortLink module
* [ ] CRUD completo

### Redirect Service

* [ ] Bootstrap Fastify
* [ ] Integração Redis
* [ ] Fallback PostgreSQL
* [ ] Redirect HTTP 301/302

### Edge

* [ ] Envoy routing
* [ ] Health checks

---

## 12. Decisões Importantes

* Redirect não passa por NestJS
* Cache-first sempre
* Simplicidade > abstração
* Um domínio, um propósito

---

## **Instruções (seguir estritamente na ordem)**

### **1. Análise do projeto e boilerplate**

* Analise o projeto como se estivesse avaliando um boilerplate inicial
* Identifique:

  * responsabilidades de cada camada
  * possíveis acoplamentos indevidos
  * sobreposição ou excesso de tecnologias
  * riscos arquiteturais e operacionais
* Registre:

  * pontos positivos
  * pontos problemáticos
  * decisões que exigem validação futura

---

### **2. Organização de dependências e diretórios**

* Proponha uma **estrutura de diretórios ideal**, considerando:

  * separação clara entre:

    * aplicações (apps)
    * serviços independentes (services)
    * bibliotecas compartilhadas (libs/shared)
    * infraestrutura (infra)
* Indique:

  * quando usar monorepo vs multirepo
  * estratégia de versionamento
  * isolamento de build e deploy
* Recomende:

  * dependências essenciais
  * dependências opcionais
  * dependências que devem ser evitadas
* Justifique tecnicamente todas as decisões

---

### **3. Levantamento de necessidades do projeto**

* Identifique **todas as necessidades técnicas**, incluindo as não mencionadas explicitamente
* Organize em **checklist**, cobrindo no mínimo:

  * arquitetura e modularização
  * segurança (auth, service-to-service, dados)
  * comunicação síncrona e assíncrona
  * observabilidade
  * escalabilidade e resiliência
  * governança e ciclo de vida dos dados
  * versionamento de APIs
  * ambientes (dev, staging, prod)
  * CI/CD
  * custos e eficiência operacional

---

### **4. Plano de ação sequencial**

* Crie um plano de ação **passo a passo**
* Cada passo deve conter:

  * objetivo
  * ações concretas
  * resultado esperado
* A ordem deve permitir:

  * organizar o projeto
  * corrigir lacunas
  * evoluir até um estado produtivo estável

---

## **Regras de saída**

* Gere **somente** o conteúdo do arquivo `origami.md`
* Utilize Markdown bem estruturado
* Não inclua explicações fora do documento
* Não use linguagem promocional ou vaga
* Priorize clareza, precisão técnica e pragmatismo

---