# ADR-005: Vitest como Framework de Testes

## Status

Aceito

## Contexto

O projeto utilizava Jest como framework de testes, mas Jest apresenta algumas limitações quando trabalhando com módulos ES nativos (ESM) e a configuração `"type": "module"`. Com o projeto configurado para usar `module: "nodenext"` e ESM puro, encontrávamos complexidades desnecessárias na configuração do Jest, especialmente com `ts-jest` e transformações de módulos.

Além disso:

- Jest tem performance inferior em projetos TypeScript com ESM
- Configuração complexa com `ts-jest` para suportar decoradores do NestJS
- Dependências adicionais (ts-jest, babel plugins) para funcionar adequadamente
- Jest está em modo de manutenção com desenvolvimento mais lento

## Decisão

Migrar do Jest para o Vitest como framework de testes principal para todo o projeto.

### Configuração Adotada

#### Dependências

- `vitest ^3.0.0` - Framework de testes principal
- `@vitest/ui ^3.0.0` - Interface visual para testes
- `@vitest/coverage-v8 ^3.0.0` - Coverage com V8
- `unplugin-swc ^1.5.9` - Suporte a decoradores NestJS

#### Arquivos de Configuração

- `vitest.config.ts` - Testes unitários (src/\*_/_.spec.ts)
- `vitest.config.e2e.ts` - Testes E2E (test/\*_/_.e2e-spec.ts)

#### Scripts NPM

```json
{
  "test": "vitest run",
  "test:watch": "vitest",
  "test:cov": "vitest run --coverage",
  "test:ui": "vitest --ui",
  "test:e2e": "vitest run --config vitest.config.e2e.ts"
}
```

## Consequências

### Positivas

#### Performance

- **10x mais rápido**: Vitest usa Vite/esbuild para transformação, muito mais rápido que ts-jest
- **Watch mode inteligente**: Apenas testa arquivos modificados
- **HMR para testes**: Hot Module Replacement acelera re-execuções

#### Compatibilidade ESM Nativa

- **Zero configuração** para ESM: Funciona nativamente com `"type": "module"`
- **Importações modernas**: Suporta top-level await, import.meta, etc.
- **Sem transformações complexas**: Não precisa de babel ou ts-jest

#### Developer Experience

- **API compatível com Jest**: Migração suave, mesma sintaxe (`describe`, `it`, `expect`)
- **UI Mode**: Interface visual moderna para debug de testes
- **Vite ecosystem**: Integração com plugins Vite
- **Stack traces melhores**: Erros mais claros e navegáveis

#### NestJS

- **unplugin-swc**: Suporte completo a decoradores TypeScript
- **Dependency Injection funciona**: Testes de integração NestJS funcionam perfeitamente
- **Mesmo comportamento**: Test.createTestingModule() funciona como esperado

### Negativas

#### Curva de Aprendizado

- Alguns desenvolvedores precisam aprender diferenças pequenas (poucas)
- Documentação do Vitest ainda em crescimento comparada ao Jest

#### Ecossistema

- Alguns plugins específicos de Jest podem não ter equivalentes diretos
- Snapshots têm formato ligeiramente diferente (requer atualização)

#### Configuração Inicial

- Necessário adicionar `unplugin-swc` para decoradores NestJS
- Configurações separadas para unit e e2e tests

### Mitigação dos Riscos

1. **Compatibilidade**: API do Vitest é praticamente idêntica ao Jest
2. **Suporte NestJS**: unplugin-swc garante compatibilidade total
3. **Documentação**: Este ADR + comentários em configs + exemplos de teste
4. **Rollback fácil**: Configuração Jest preservada no Git até validação completa

## Alternativas Consideradas

### Continuar com Jest

- ❌ Performance inferior
- ❌ Configuração complexa com ESM
- ❌ Dependências extras (ts-jest, babel)

### Jest com SWC

- ⚠️ Melhor que ts-jest, mas ainda inferiorperformance Vitest
- ⚠️ Configuração não trivial

### Outras (Ava, Tape, etc.)

- ❌ Ecossistema menor
- ❌ Menos features (UI, coverage integrado)
- ❌ API diferente (migração mais complexa)

## Compatibilidade

### Node.js

- ✅ Node v24.11.1 LTS (projeto)
- ✅ Node >= 18 (requisito mínimo)

### TypeScript

- ✅ TypeScript 5.7.3
- ✅ `module: "nodenext"` com ESM
- ✅ `target: "ES2023"`

### NestJS

- ✅ NestJS 11.x
- ✅ Decoradores suportados via unplugin-swc
- ✅ @nestjs/testing funciona perfeitamente

## Referências

- [Documentação Vitest](https://vitest.dev/)
- [Vitest + NestJS Guide](https://docs.nestjs.com/recipes/swc#vitest)
- [unplugin-swc](https://github.com/unplugin/unplugin-swc)
- [Comparação Jest vs Vitest](https://vitest.dev/guide/comparisons.html)

## Exemplo de Migração

### Antes (Jest)

```typescript
// jest.config.ts
import type { Config } from 'jest';

const config: Config = {
  preset: 'ts-jest/presets/default-esm',
  testEnvironment: 'node',
  extensionsToTreatAsEsm: ['.ts'],
  transform: {
    '^.+\\.ts$': ['ts-jest', { useESM: true }],
  },
  moduleNameMapper: {
    '^(\\.{1,2}/.*)\\.js$': '$1',
  },
};
```

### Depois (Vitest)

```typescript
// vitest.config.ts
import { defineConfig } from 'vitest/config';
import swc from 'unplugin-swc';

export default defineConfig({
  plugins: [swc.vite()],
  test: {
    globals: true,
    environment: 'node',
    include: ['src/**/*.spec.ts'],
  },
});
```

## Data de Implementação

13 de Fevereiro de 2026

## Revisão

Este documento deve ser revisado em:

- Agosto de 2026 (6 meses) - Avaliar satisfação e performance real
- Ao encontrar limitações significativas do Vitest
- Quando houver mudanças no ecossistema de testes JavaScript
