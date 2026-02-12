# Code Quality & Formatting Patterns

Data: 12 de Fevereiro de 2026  
Status: ✅ Implementado

## Visão Geral

Este documento descreve as configurações e padrões de qualidade de código implementados no monorepo Origami, incluindo linting, formatação, e automação via Git hooks.

## 📋 Sumário

- [ESLint Configuration](#eslint-configuration)
- [Prettier Configuration](#prettier-configuration)
- [Git Hooks (Husky)](#git-hooks-husky)
- [CI/CD Integration](#cicd-integration)
- [Troubleshooting](#troubleshooting)

---

## ESLint Configuration

### Estrutura

Todos os workspaces agora possuem configuração ESLint padronizada usando flat config (ESLint 9+):

```
📦 origami
├── packages/eslint-config/          # Configurações compartilhadas
│   ├── base.js                      # Config base para TypeScript
│   ├── react-internal.js            # Config para React
│   └── next.js                      # Config para Next.js
├── apps/api/eslint.config.mjs       # NestJS API
├── apps/redirect-service/eslint.config.mjs
├── apps/web/eslint.config.mjs       # Next.js
├── packages/auth/eslint.config.mjs
├── packages/trpc-contracts/eslint.config.mjs
└── packages/ui/eslint.config.mjs
```

### Configurações por Workspace

#### 1. API (NestJS)

**Arquivo:** `apps/api/eslint.config.mjs`

```javascript
export default tseslint.config(
  eslint.configs.recommended,
  ...tseslint.configs.recommendedTypeChecked,
  eslintPluginPrettierRecommended,
  {
    rules: {
      '@typescript-eslint/no-explicit-any': 'off',
      '@typescript-eslint/no-floating-promises': 'warn',
      '@typescript-eslint/no-unsafe-argument': 'warn',
      '@typescript-eslint/no-unsafe-return': 'warn',
      '@typescript-eslint/no-unsafe-member-access': 'warn',
      '@typescript-eslint/no-unsafe-assignment': 'warn',
      '@typescript-eslint/no-unsafe-call': 'warn',
      '@typescript-eslint/require-await': 'warn',
      '@typescript-eslint/no-unused-vars': 'warn',
    },
  },
);
```

**Script:** `"lint": "eslint \"{src,apps,libs,test}/**/*.ts\" --max-warnings 50"`

**Observações:**

- Regras de type-safety como `warn` para permitir refatoração gradual
- Limite de 50 warnings aceito temporariamente
- TypeScript strict checking habilitado

#### 2. Redirect Service

**Arquivo:** `apps/redirect-service/eslint.config.mjs`

```javascript
export default [
  ...config,
  {
    rules: {
      'turbo/no-undeclared-env-vars': 'off',
    },
  },
];
```

**Observações:**

- Desabilita validação de env vars do Turbo (gerenciadas via .env)
- Usa config base compartilhado

#### 3. Packages (@origami/auth, @origami/trpc-contracts)

**Arquivo:** `packages/auth/eslint.config.mjs`

```javascript
import { config } from '@origami/eslint-config/base';

export default config;
```

**Script:** `"lint": "eslint . --max-warnings 0"`

**Observações:**

- Zero warnings permitidos (código mais limpo)
- Config base compartilhado

#### 4. UI Package (React)

**Arquivo:** `packages/ui/eslint.config.mjs`

```javascript
import { config } from '@origami/eslint-config/react-internal';

export default config;
```

**Observações:**

- Inclui regras específicas do React
- React hooks validation
- JSX sem necessidade de `import React`

### Dependências Adicionadas

Todos os workspaces com linting agora incluem:

```json
{
  "devDependencies": {
    "@origami/eslint-config": "workspace:*",
    "@origami/typescript-config": "workspace:*",
    "eslint": "^9.39.1"
  }
}
```

### Correções Aplicadas

#### 1. @origami/auth

**Problema:** Imports não utilizados e tipo `any`

**Correção:**

```typescript
// Antes
import { createHash, createPrivateKey, createPublicKey, generateKeyPairSync } from 'node:crypto';
private extractToken(request: any): string | undefined {

// Depois
import { createHash, generateKeyPairSync } from 'node:crypto';
private extractToken(request: Record<string, unknown>): string | undefined {
```

#### 2. apps/api

**Problema:** Parâmetro não utilizado em método

**Correção:**

```typescript
// Antes
private async refreshLocal(
  refreshToken: string,
  context: { ip?: string; userAgent?: string; channel?: string },
): Promise<TokenResponse> {
  // context nunca usado
}

// Depois
private async refreshLocal(
  refreshToken: string,
): Promise<TokenResponse> {
  // parâmetro removido
}
```

---

## Prettier Configuration

### Configuração Global

**Arquivo:** `.prettierrc`

```json
{
  "semi": true,
  "singleQuote": true,
  "tabWidth": 2,
  "trailingComma": "all",
  "printWidth": 100,
  "endOfLine": "lf",
  "arrowParens": "always",
  "bracketSpacing": true
}
```

### Regras Explicadas

| Regra            | Valor    | Descrição                                |
| ---------------- | -------- | ---------------------------------------- |
| `semi`           | `true`   | Sempre usar ponto-e-vírgula              |
| `singleQuote`    | `true`   | Aspas simples em strings                 |
| `tabWidth`       | `2`      | 2 espaços de indentação                  |
| `trailingComma`  | `all`    | Vírgulas finais em objetos/arrays        |
| `printWidth`     | `100`    | Máximo de 100 caracteres por linha       |
| `endOfLine`      | `lf`     | Line endings Unix (melhor para Git)      |
| `arrowParens`    | `always` | Parênteses em arrow functions `(x) => y` |
| `bracketSpacing` | `true`   | Espaços em objetos `{ foo: bar }`        |

### Arquivos Ignorados

**Arquivo:** `.prettierignore`

```
# Dependencies
node_modules
.pnp
.pnp.js

# Build outputs
dist
build
.next
out
.turbo

# Logs
*.log

# Generated
prisma/migrations/*.sql
pnpm-lock.yaml
package-lock.json
yarn.lock
```

### Mudanças Aplicadas

1. **Removido:** `apps/api/.prettierrc` (duplicado)
2. **Centralizado:** Todas as regras no `.prettierrc` raiz
3. **Formatado:** Todos os arquivos `.ts`, `.tsx`, `.json`, `.md`

---

## Git Hooks (Husky)

### Estrutura

```
.husky/
├── pre-commit        # Roda antes do commit
└── commit-msg        # Valida mensagem do commit
```

### Pre-commit Hook

**Arquivo:** `.husky/pre-commit`

```bash
pnpm lint-staged
```

**Ação:** Formata automaticamente arquivos staged antes do commit

### Commit-msg Hook

**Arquivo:** `.husky/commit-msg`

```bash
npx --no -- commitlint --edit ${1}
```

**Ação:** Valida mensagem de commit (Conventional Commits)

### Lint-staged Configuration

**Arquivo:** `package.json`

```json
{
  "lint-staged": {
    "*.{ts,tsx,json,md}": ["prettier --write"]
  }
}
```

**Comportamento:**

- Roda apenas em arquivos que estão no staging area
- Formata automaticamente com Prettier
- Se houver erro, aborta o commit
- Mudanças formatadas são adicionadas ao commit automaticamente

### Dependências

```json
{
  "devDependencies": {
    "husky": "^9.1.7",
    "lint-staged": "^16.2.7",
    "@commitlint/cli": "^19.6.1",
    "@commitlint/config-conventional": "^19.6.0"
  }
}
```

---

## CI/CD Integration

### GitHub Actions Workflow

**Arquivo:** `.github/workflows/ci.yml`

#### Mudança Crítica: Versão do pnpm

**Problema Anterior:**

```yaml
- uses: pnpm/action-setup@v4
  with:
    version: 9 # ❌ Conflito com packageManager
```

**Correção:**

```yaml
- uses: pnpm/action-setup@v4
  # ✅ Usa automaticamente a versão do package.json
```

**Motivo:** O campo `packageManager: "pnpm@9.0.0"` no `package.json` já define a versão. Especificar novamente no workflow causava conflito.

#### Jobs do CI

1. **lint-and-typecheck**
   - Roda `pnpm turbo lint`
   - Roda `pnpm turbo typecheck`
   - Falha se warnings > limite definido

2. **test**
   - Roda após lint-and-typecheck
   - Executa testes unitários e E2E
   - Usa serviços PostgreSQL e Redis

3. **build**
   - Roda após test
   - Valida que build está OK

---

## Scripts Úteis

### Root (package.json)

```json
{
  "scripts": {
    "lint": "turbo run lint",
    "format": "prettier --write \"**/*.{ts,tsx,md}\"",
    "check-types": "turbo run check-types"
  }
}
```

### Comandos

```bash
# Formatar tudo
pnpm format

# Lint em todos os workspaces
pnpm lint

# Verificar formatação (sem modificar)
pnpm prettier --check "**/*.{ts,tsx,json,md}"

# Lint em workspace específico
pnpm --filter @origami/auth lint

# Type check
pnpm check-types
```

---

## Troubleshooting

### Erro: "ESLint couldn't find eslint.config.js"

**Causa:** Package não tem configuração ESLint

**Solução:**

1. Criar `eslint.config.mjs` no package
2. Usar config compartilhado:
   ```javascript
   import { config } from '@origami/eslint-config/base';
   export default config;
   ```
3. Adicionar dependências ao `package.json`

### Erro: "Multiple versions of pnpm specified"

**Causa:** Conflito entre `version` no workflow e `packageManager` no package.json

**Solução:**

```yaml
# .github/workflows/ci.yml
- uses: pnpm/action-setup@v4
  # Remover: with: version: 9
```

### Warning: "Unsafe assignment of any value"

**Causa:** TypeScript strict mode detecta uso de `any`

**Soluções:**

1. **Preferível:** Adicionar tipos corretos
2. **Temporário:** Adicionar regra como `warn` no eslint.config.mjs
3. **Última opção:** Desabilitar regra específica

```javascript
rules: {
  '@typescript-eslint/no-unsafe-assignment': 'warn',
}
```

### Prettier não está formatando no pre-commit

**Diagnóstico:**

```bash
# Verificar se hook existe e é executável
ls -la .husky/pre-commit

# Testar manualmente
pnpm lint-staged
```

**Solução:**

```bash
# Tornar executável
chmod +x .husky/pre-commit

# Reinstalar Husky
pnpm husky install
```

---

## Boas Práticas

### 1. Commits

✅ **DO:**

```bash
git add .
git commit -m "feat: adicionar autenticação OAuth2"
# Hook formata automaticamente
```

❌ **DON'T:**

```bash
git commit --no-verify -m "WIP"
# Pula validação e formatação
```

### 2. Lint

✅ **DO:**

- Corrigir warnings gradualmente
- Usar tipos específicos em vez de `any`
- Rodar `pnpm lint` antes de push

❌ **DON'T:**

- Desabilitar regras sem justificativa
- Deixar warnings acumularem
- Usar `eslint-disable` indiscriminadamente

### 3. Formatação

✅ **DO:**

- Deixar Prettier formatar automaticamente
- Configurar IDE para formatar ao salvar
- Manter `.prettierrc` atualizado

❌ **DON'T:**

- Formatar manualmente
- Usar configurações diferentes no IDE
- Commitar código não formatado

---

## Próximos Passos

### Curto Prazo

- [ ] Reduzir warnings da API de 50 para 0
- [ ] Adicionar Prettier check no CI
- [ ] Configurar import sorting (prettier-plugin-sort-imports)

### Médio Prazo

- [ ] Implementar ESLint plugins específicos (security, performance)
- [ ] Adicionar Stylelint para CSS/SCSS
- [ ] Configurar spell checking nos comentários

### Longo Prazo

- [ ] Integrar SonarQube para análise de código
- [ ] Adicionar mutation testing
- [ ] Automatizar code review com Danger.js

---

## Referências

- [ESLint v9 Flat Config](https://eslint.org/docs/latest/use/configure/configuration-files)
- [Prettier Configuration](https://prettier.io/docs/en/configuration.html)
- [Husky Documentation](https://typicode.github.io/husky/)
- [Lint-staged](https://github.com/okonet/lint-staged)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [TypeScript ESLint](https://typescript-eslint.io/)
