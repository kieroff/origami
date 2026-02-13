# Guia de Testes com Vitest

Este documento descreve como escrever e executar testes no projeto Origami usando Vitest.

## 📚 Índice

- [Visão Geral](#visão-geral)
- [Comandos Disponíveis](#comandos-disponíveis)
- [Estrutura de Testes](#estrutura-de-testes)
- [Escrevendo Testes](#escrevendo-testes)
- [Configurações](#configurações)
- [Melhores Práticas](#melhores-práticas)
- [Troubleshooting](#troubleshooting)

## Visão Geral

O projeto utiliza **Vitest** como framework de testes, que oferece:

- ⚡ Performance superior (10x mais rápido que Jest)
- 🔥 Hot Module Replacement para testes
- 🎨 UI Mode para visualização interativa
- 🧪 API compatível com Jest
- 📦 Suporte nativo a ESM e módulos NodeNext
- 🎯 Integração perfeita com NestJS via unplugin-swc

## Comandos Disponíveis

### Apps (API, Serviços)

```bash
# Testes unitários
pnpm test              # Executa todos os testes unitários
pnpm test:watch        # Modo watch (re-executa ao salvar)
pnpm test:ui           # Abre interface visual dos testes
pnpm test:cov          # Gera relatório de coverage

# Testes E2E
pnpm test:e2e          # Executa testes end-to-end

# Exemplos específicos
cd apps/api
pnpm test              # Testa apenas a API
pnpm test:watch        # Watch mode na API
```

### Workspace (Root)

```bash
# Do root do projeto, você pode rodar testes de todo o monorepo
pnpm --filter @origami/api test
pnpm --filter @origami/redirect-service test

# Ou em todos os workspaces
turbo run test
```

## Estrutura de Testes

```
apps/api/
├── src/
│   ├── app.controller.spec.ts       # Testes unitários ao lado do código
│   ├── app.controller.ts
│   ├── auth/
│   │   ├── auth.service.spec.ts
│   │   └── auth.service.ts
│   └── ...
├── test/
│   ├── app.e2e-spec.ts              # Testes E2E separados
│   └── ...
├── vitest.config.ts                  # Config para testes unitários
└── vitest.config.e2e.ts              # Config para testes E2E
```

### Convenções de Nomenclatura

- Testes unitários: `*.spec.ts` (ao lado do arquivo testado)
- Testes E2E: `*.e2e-spec.ts` (na pasta `test/`)
- Testes de integração: `*.integration.spec.ts`

## Escrevendo Testes

### Testes Unitários (NestJS)

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { AppController } from './app.controller';
import { AppService } from './app.service';

describe('AppController', () => {
  let controller: AppController;
  let service: AppService;

  // Mock de dependências
  const mockService = {
    getHello: vi.fn().mockReturnValue('Hello World'),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AppController],
      providers: [
        {
          provide: AppService,
          useValue: mockService,
        },
      ],
    }).compile();

    controller = module.get<AppController>(AppController);
    service = module.get<AppService>(AppService);
  });

  afterEach(() => {
    vi.clearAllMocks();
  });

  describe('getHello', () => {
    it('should return hello message', () => {
      const result = controller.getHello();

      expect(result).toBe('Hello World');
      expect(mockService.getHello).toHaveBeenCalled();
    });
  });
});
```

### Testes E2E (NestJS)

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from './../src/app.module';

describe('AppController (e2e)', () => {
  let app: INestApplication;

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  afterEach(async () => {
    if (app) {
      await app.close();
    }
  });

  it('/ (GET)', () => {
    return request(app.getHttpServer()).get('/').expect(200).expect('Origami API is running! 🚀');
  });
});
```

### Mocking com Vitest

```typescript
// Mock de módulos
vi.mock('./service', () => ({
  MyService: vi.fn().mockImplementation(() => ({
    getData: vi.fn().mockResolvedValue({ data: 'test' }),
  })),
}));

// Spy em métodos
const spy = vi.spyOn(service, 'method');
expect(spy).toHaveBeenCalledWith('arg1', 'arg2');

// Mock de timers
vi.useFakeTimers();
vi.advanceTimersByTime(1000);
vi.useRealTimers();

// Mock de datas
const mockDate = new Date('2026-02-13');
vi.setSystemTime(mockDate);
```

### Assertions Comuns

```typescript
// Valores
expect(value).toBe(42);
expect(value).toEqual({ key: 'value' });
expect(value).toBeDefined();
expect(value).toBeTruthy();

// Arrays
expect(array).toHaveLength(3);
expect(array).toContain('item');
expect(array).toEqual(expect.arrayContaining([1, 2]));

// Objetos
expect(obj).toHaveProperty('key', 'value');
expect(obj).toMatchObject({ key: 'value' });

// Funções
expect(fn).toHaveBeenCalled();
expect(fn).toHaveBeenCalledWith('arg1', 'arg2');
expect(fn).toHaveBeenCalledTimes(2);

// Promises
await expect(promise).resolves.toBe('value');
await expect(promise).rejects.toThrow('error');

// Tipos
expect(value).toBeTypeOf('string');
expect(value).toBeInstanceOf(MyClass);
```

## Configurações

### vitest.config.ts (Testes Unitários)

```typescript
import { defineConfig } from 'vitest/config';
import swc from 'unplugin-swc';

export default defineConfig({
  plugins: [swc.vite()], // Necessário para decoradores NestJS
  test: {
    globals: true, // Usa describe, it, expect sem imports
    environment: 'node', // Ambiente Node.js
    include: ['src/**/*.spec.ts'],
    exclude: ['node_modules', 'dist', 'test/**/*'],
    coverage: {
      provider: 'v8',
      reporter: ['text', 'json', 'html', 'lcov'],
      exclude: ['node_modules/', 'dist/', '**/*.spec.ts', '**/*.e2e-spec.ts', '**/main.ts'],
    },
    pool: 'threads',
    poolOptions: {
      threads: {
        singleThread: true, // Importante para NestJS DI
      },
    },
  },
});
```

### vitest.config.e2e.ts (Testes E2E)

```typescript
import { defineConfig } from 'vitest/config';
import swc from 'unplugin-swc';

export default defineConfig({
  plugins: [swc.vite()],
  test: {
    globals: true,
    environment: 'node',
    include: ['test/**/*.e2e-spec.ts'],
    pool: 'forks', // Isolamento maior para E2E
    poolOptions: {
      forks: {
        singleFork: true,
      },
    },
    testTimeout: 30000, // Timeout maior para E2E
    hookTimeout: 30000,
  },
});
```

## Melhores Práticas

### 1. Use Mocks para Dependências Externas

```typescript
// ✅ BOM - Mock de serviços externos
const mockPrisma = {
  user: {
    findUnique: vi.fn(),
    create: vi.fn(),
  },
};

// ❌ RUIM - Depender de banco real em testes unitários
```

### 2. Testes Devem Ser Isolados

```typescript
// ✅ BOM - Limpa estado entre testes
afterEach(() => {
  vi.clearAllMocks();
  vi.resetModules();
});

// ❌ RUIM - Deixar estado compartilhado entre testes
```

### 3. Nomeie Testes Claramente

```typescript
// ✅ BOM - Descrição clara do comportamento
it('should throw UnauthorizedException when token is invalid', () => {
  // ...
});

// ❌ RUIM - Pouco descritivo
it('should work', () => {
  // ...
});
```

### 4. Use describe para Agrupar

```typescript
describe('UserService', () => {
  describe('createUser', () => {
    it('should create user with valid data', () => {});
    it('should throw error if email exists', () => {});
    it('should hash password before saving', () => {});
  });

  describe('findUser', () => {
    it('should return user by id', () => {});
    it('should return null if not found', () => {});
  });
});
```

### 5. Teste Casos de Erro

```typescript
// ✅ BOM - Testa tanto sucesso quanto falha
it('should throw BadRequestException for invalid input', async () => {
  await expect(service.create({ invalid: 'data' })).rejects.toThrow(BadRequestException);
});
```

### 6. Coverage Não É Tudo

- Foque em testar comportamentos críticos
- 80-90% de coverage é um bom alvo
- Coverage 100% não garante código livre de bugs

## Troubleshooting

### "Cannot find module" em testes

```typescript
// Verifique que os imports usam extensões .js (não .ts)
import { User } from './user.js'; // ✅ Correto
import { User } from './user'; // ❌ Pode falhar
```

### Decoradores não funcionam

```bash
# Certifique-se de ter unplugin-swc instalado
pnpm add -D unplugin-swc

# E configurado no vitest.config.ts
import swc from 'unplugin-swc'
plugins: [swc.vite()]
```

### Testes E2E falhando por timeout

```typescript
// Aumente o timeout no vitest.config.e2e.ts
test: {
  testTimeout: 60000,  // 60 segundos
  hookTimeout: 60000,
}
```

### Prisma Client não inicializado

```bash
# Gere o Prisma Client antes de rodar testes
pnpm prisma:generate

# Ou adicione no prebuild
"scripts": {
  "pretest": "prisma generate"
}
```

### Testes muito lentos

```typescript
// Use singleThread para testes NestJS
poolOptions: {
  threads: {
    singleThread: true,
  },
}

// Ou paralelismo controlado
test: {
  maxConcurrency: 5,
  pool: 'threads',
}
```

## UI Mode

O Vitest UI oferece uma interface visual poderosa:

```bash
pnpm test:ui
```

Recursos:

- ✅ Visualização de todos os testes
- 🔍 Filtros por nome, arquivo, status
- 📊 Coverage visual por arquivo
- 🐛 Debug inline com breakpoints
- 📈 Gráficos de performance

## Watch Mode

```bash
pnpm test:watch
```

Watch mode re-executa apenas testes afetados por mudanças:

- Testa apenas arquivos modificados
- Re-testa dependências afetadas
- Extremamente rápido com HMR

## Coverage Report

```bash
# Gera coverage
pnpm test:cov

# Abre relatório HTML
open coverage/index.html
```

Formatos disponíveis:

- **text**: No terminal
- **html**: Navegável no browser
- **lcov**: Para CI/CD (SonarQube, Codecov)
- **json**: Para ferramentas customizadas

## Migração do Jest

Se você tem testes Jest antigos:

1. API é 99% compatível (describe, it, expect, etc.)
2. Mude `jest.fn()` para `vi.fn()`
3. Mude `jest.mock()` para `vi.mock()`
4. Remova imports de globals se configurou `globals: true`

```typescript
// Jest
import { jest } from '@jest/globals';
jest.fn();

// Vitest
vi.fn(); // globals: true
// ou
import { vi } from 'vitest';
vi.fn();
```

## Referências

- [Vitest Docs](https://vitest.dev/)
- [Vitest API](https://vitest.dev/api/)
- [NestJS Testing](https://docs.nestjs.com/fundamentals/testing)
- [Supertest Docs](https://github.com/visionmedia/supertest)
- [ADR-005: Vitest](./decisions/ADR-005-vitest-test-framework.md)

## Suporte

Em caso de dúvidas:

1. Consulte este guia
2. Veja exemplos em `apps/api/src/**/*.spec.ts`
3. Consulte a [documentação do Vitest](https://vitest.dev/)
4. Abra uma issue no repositório
