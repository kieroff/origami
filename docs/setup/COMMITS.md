# Conventional Commits e Husky

Este projeto utiliza Husky e Commitlint para garantir que as mensagens de commit sigam o padrão Conventional Commits.

## 📝 Formato das Mensagens de Commit

As mensagens de commit devem seguir o formato:

```
<tipo>(<escopo>): <descrição>

[corpo opcional]

[rodapé(s) opcional(is)]
```

### Tipos Permitidos

- **feat**: Nova funcionalidade
- **fix**: Correção de bug
- **docs**: Mudanças na documentação
- **style**: Formatação, espaços em branco, etc (não afeta o código)
- **refactor**: Refatoração de código
- **perf**: Melhoria de performance
- **test**: Adição ou correção de testes
- **build**: Mudanças no sistema de build ou dependências
- **ci**: Mudanças em arquivos de CI/CD
- **chore**: Outras mudanças que não modificam src ou test
- **revert**: Reverter commit anterior

### Exemplos

```bash
feat(auth): adicionar autenticação JWT

fix(api): corrigir erro na validação de email

docs(readme): atualizar instruções de instalação

refactor(users): simplificar lógica de validação

test(auth): adicionar testes para login
```

## 🚀 Instalação

Execute o seguinte comando para instalar as dependências:

```bash
pnpm install
```

Isso instalará automaticamente o Husky através do script `prepare`.

## ✅ Validação

Quando você tentar fazer um commit, o Husky executará o Commitlint automaticamente para validar a mensagem. Se a mensagem não estiver no formato correto, o commit será rejeitado.

## 🛠️ Configuração

A configuração do Commitlint está em `commitlint.config.js` e pode ser ajustada conforme necessário.
