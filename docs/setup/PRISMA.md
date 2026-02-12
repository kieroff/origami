# Prisma Setup - API

Configuração completa do Prisma ORM no projeto.

## ✅ Dependências Instaladas

```json
{
  "dependencies": {
    "@prisma/client": "^6.19.1"
  },
  "devDependencies": {
    "prisma": "^6.19.1",
    "ts-node": "^10.9.2"
  }
}
```

## 📁 Estrutura

```
apps/api/
├── prisma/
│   ├── schema.prisma        # Schema do banco
│   ├── seed.ts              # Script de seed
│   └── migrations/          # Histórico de migrations
├── src/
│   └── prisma/
│       ├── prisma.module.ts # Módulo global do Prisma
│       └── prisma.service.ts # Service com lifecycle hooks
├── .env                     # Variáveis de ambiente
└── .env.example             # Exemplo de configuração
```

## 🚀 Quick Start

### 1. Configurar Ambiente

```bash
# Copiar exemplo de .env (já feito)
cp apps/api/.env.example apps/api/.env

# Verificar DATABASE_URL
# DATABASE_URL="postgresql://origami:origami@localhost:5432/origamidb?schema=public"
```

### 2. Gerar Cliente Prisma

```bash
cd apps/api
pnpm prisma:generate
```

### 3. Executar Migrations

```bash
# Criar e aplicar migration
pnpm prisma:migrate

# Ou aplicar migrations existentes (produção)
pnpm prisma:migrate:deploy
```

### 4. Popular Banco (Opcional)

```bash
pnpm prisma:seed
```

### 5. Setup Completo (First Time)

```bash
# Executa: generate + migrate + seed
pnpm db:setup
```

## 📜 Scripts Disponíveis

### Desenvolvimento

```bash
# Gerar Prisma Client
pnpm prisma:generate

# Criar nova migration
pnpm prisma:migrate

# Resetar banco (⚠️ perde dados)
pnpm prisma:migrate:reset

# Abrir Prisma Studio (UI visual)
pnpm prisma:studio

# Popular banco com dados
pnpm prisma:seed

# Setup completo
pnpm db:setup
```

### Produção

```bash
# Aplicar migrations (não cria novas)
pnpm prisma:migrate:deploy
```

### Utilitários

```bash
# Push schema sem criar migration (prototipagem)
pnpm prisma:push

# Puxar schema do banco existente
pnpm prisma:pull

# Formatar schema.prisma
pnpm prisma:format
```

## 🗄️ Schema Atual

```prisma
model User {
  id        String   @id @default(uuid())
  email     String   @unique
  name      String?
  password  String
  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")

  @@map("users")
}
```

## 💡 Uso no Código

### Injetar PrismaService

```typescript
import { Injectable } from '@nestjs/common';
import { PrismaService } from './prisma/prisma.service';

@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  async findAll() {
    return this.prisma.user.findMany();
  }

  async findOne(id: string) {
    return this.prisma.user.findUnique({
      where: { id },
    });
  }

  async create(data: CreateUserDto) {
    return this.prisma.user.create({
      data,
    });
  }

  async update(id: string, data: UpdateUserDto) {
    return this.prisma.user.update({
      where: { id },
      data,
    });
  }

  async remove(id: string) {
    return this.prisma.user.delete({
      where: { id },
    });
  }
}
```

### Transações

```typescript
async transferData() {
  return this.prisma.$transaction(async (tx) => {
    const user = await tx.user.create({ data: { ... } });
    const profile = await tx.profile.create({ data: { userId: user.id } });
    return { user, profile };
  });
}
```

### Raw Queries

```typescript
async customQuery() {
  return this.prisma.$queryRaw`
    SELECT * FROM users WHERE email LIKE ${'%@origami.dev'}
  `;
}
```

## 🔄 Workflow de Desenvolvimento

### 1. Adicionar Novo Model

```prisma
// prisma/schema.prisma
model Post {
  id        String   @id @default(uuid())
  title     String
  content   String?
  published Boolean  @default(false)
  authorId  String   @map("author_id")
  author    User     @relation(fields: [authorId], references: [id])
  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")

  @@map("posts")
}

// Adicionar relação no User
model User {
  // ... campos existentes
  posts     Post[]
}
```

### 2. Criar Migration

```bash
pnpm prisma:migrate
# Nome da migration: add_posts_table
```

### 3. Atualizar Seed (Opcional)

```typescript
// prisma/seed.ts
const post = await prisma.post.create({
  data: {
    title: 'Hello World',
    content: 'My first post',
    author: {
      connect: { email: 'admin@origami.dev' },
    },
  },
});
```

### 4. Usar no Código

```typescript
// O tipo já está disponível automaticamente
const posts = await this.prisma.post.findMany({
  include: {
    author: true,
  },
});
```

## 🛠️ Prisma Studio

Interface visual para visualizar e editar dados:

```bash
pnpm prisma:studio

# Abre em http://localhost:5555
```

## 🔍 Troubleshooting

### "Prisma Client not generated"

```bash
pnpm prisma:generate
```

### Migration falha

```bash
# Ver status das migrations
pnpm prisma migrate status

# Resolver migrations pendentes
pnpm prisma migrate resolve --applied "20260109212338_init"

# Ou resetar (⚠️ perde dados)
pnpm prisma:migrate:reset
```

### Schema fora de sincronia

```bash
# Modo desenvolvimento (cria migration)
pnpm prisma:migrate

# Ou push direto (prototipagem)
pnpm prisma:push
```

### Erro de conexão

```bash
# Verificar se PostgreSQL está rodando
pnpm infra:status

# Ver logs
pnpm infra:logs

# Verificar .env
cat apps/api/.env | grep DATABASE_URL
```

## 📚 Recursos

- [Documentação Oficial](https://www.prisma.io/docs)
- [Prisma Schema Reference](https://www.prisma.io/docs/reference/api-reference/prisma-schema-reference)
- [Prisma Client API](https://www.prisma.io/docs/reference/api-reference/prisma-client-reference)
- [Best Practices](https://www.prisma.io/docs/guides/performance-and-optimization)

## ✅ Checklist de Validação

- [x] Prisma Client instalado (`@prisma/client`)
- [x] Prisma CLI instalado (`prisma`)
- [x] Schema configurado (`prisma/schema.prisma`)
- [x] `.env` criado com `DATABASE_URL`
- [x] Cliente gerado (`prisma generate`)
- [x] Migration inicial criada
- [x] PrismaService criado e injetável
- [x] PrismaModule exportado globalmente
- [x] Scripts configurados no `package.json`
- [x] Seed script criado
- [x] Teste de conexão realizado

## 🚀 Próximos Passos

1. ✅ Criar módulos de domínio (Users, Auth, etc.)
2. ✅ Adicionar validação com class-validator
3. ✅ Implementar DTOs tipados
4. ✅ Configurar relacionamentos entre entidades
5. ✅ Adicionar middlewares do Prisma (soft delete, etc.)
6. ✅ Configurar logging de queries
