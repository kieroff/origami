# Origami API

API backend do projeto Origami construída com NestJS, Prisma e Redis.

## 🚀 Setup Rápido

### 1. Instalar dependências

```bash
pnpm install
```

### 2. Configurar variáveis de ambiente

```bash
cp .env.example .env
```

### 3. Subir infraestrutura (Docker)

```bash
cd ../../infra
docker-compose up -d
bash scripts/vault/init.sh
bash scripts/vault/seed.dev.sh
cd ../apps/api
```

### 4. Rodar migrations do Prisma

```bash
pnpm prisma:generate
pnpm prisma:migrate
pnpm prisma:seed
```

### 5. Iniciar servidor de desenvolvimento

```bash
pnpm dev
```

API rodando em: http://localhost:3000

## 📡 Endpoints

- `GET /` - Hello world
- `GET /health` - Health check (verifica Postgres e Redis)

## 🗄️ Prisma

### Comandos úteis

```bash
# Gerar Prisma Client
pnpm prisma:generate

# Criar migration
pnpm prisma:migrate

# Abrir Prisma Studio (UI visual do banco)
pnpm prisma:studio

# Popular banco com dados de teste
pnpm prisma:seed
```

### Estrutura

- Schema: `prisma/schema.prisma`
- Migrations: `prisma/migrations/`
- Seed: `prisma/seed.ts`

## 🔧 Tecnologias

- **NestJS** - Framework
- **Prisma** - ORM
- **PostgreSQL** - Banco de dados
- **Redis** - Cache e sessões
- **TypeScript** - Linguagem

## 📝 Scripts

```bash
pnpm dev              # Desenvolvimento com hot reload
pnpm build            # Build para produção
pnpm start            # Rodar build de produção
pnpm lint             # Linter
pnpm test             # Testes unitários
pnpm test:e2e         # Testes E2E
```

## 🏗️ Estrutura de Diretórios

```
src/
├── prisma/           # PrismaService (Global)
├── redis/            # RedisService (Global)
├── app.module.ts     # Módulo raiz
├── app.controller.ts # Controller principal
├── app.service.ts    # Service principal
└── main.ts           # Entry point
```

## 🔐 Variáveis de Ambiente

Ver [.env.example](.env.example) para todas as variáveis disponíveis.

Principais:

- `DATABASE_URL` - Connection string do Postgres
- `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD` - Configuração Redis
- `PORT` - Porta do servidor (padrão: 3000)

## 📚 Documentação

- [NestJS](https://docs.nestjs.com/)
- [Prisma](https://www.prisma.io/docs/)
- [ioredis](https://github.com/redis/ioredis)
  $ pnpm run test

# e2e tests

$ pnpm run test:e2e

# test coverage

$ pnpm run test:cov

````

## Deployment

When you're ready to deploy your NestJS application to production, there are some key steps you can take to ensure it runs as efficiently as possible. Check out the [deployment documentation](https://docs.nestjs.com/deployment) for more information.

If you are looking for a cloud-based platform to deploy your NestJS application, check out [Mau](https://mau.nestjs.com), our official platform for deploying NestJS applications on AWS. Mau makes deployment straightforward and fast, requiring just a few simple steps:

```bash
$ pnpm install -g @nestjs/mau
$ mau deploy
````

With Mau, you can deploy your application in just a few clicks, allowing you to focus on building features rather than managing infrastructure.

## Resources

Check out a few resources that may come in handy when working with NestJS:

- Visit the [NestJS Documentation](https://docs.nestjs.com) to learn more about the framework.
- For questions and support, please visit our [Discord channel](https://discord.gg/G7Qnnhy).
- To dive deeper and get more hands-on experience, check out our official video [courses](https://courses.nestjs.com/).
- Deploy your application to AWS with the help of [NestJS Mau](https://mau.nestjs.com) in just a few clicks.
- Visualize your application graph and interact with the NestJS application in real-time using [NestJS Devtools](https://devtools.nestjs.com).
- Need help with your project (part-time to full-time)? Check out our official [enterprise support](https://enterprise.nestjs.com).
- To stay in the loop and get updates, follow us on [X](https://x.com/nestframework) and [LinkedIn](https://linkedin.com/company/nestjs).
- Looking for a job, or have a job to offer? Check out our official [Jobs board](https://jobs.nestjs.com).

## Support

Nest is an MIT-licensed open source project. It can grow thanks to the sponsors and support by the amazing backers. If you'd like to join them, please [read more here](https://docs.nestjs.com/support).

## Stay in touch

- Author - [Kamil Myśliwiec](https://twitter.com/kammysliwiec)
- Website - [https://nestjs.com](https://nestjs.com/)
- Twitter - [@nestframework](https://twitter.com/nestframework)

## License

Nest is [MIT licensed](https://github.com/nestjs/nest/blob/master/LICENSE).
