# ADR-004: JWT + RBAC para Autenticação e Autorização

## Status

Aceito

## Contexto

Precisávamos de autenticação stateless e controle de acesso baseado em roles.

## Decisão

JWT com access/refresh tokens, bcrypt para hashing de senhas, RBAC via guards e decorators.

## Consequências

### Positivas

- Stateless — cada serviço pode validar tokens independentemente
- Refresh token permite renovação sem re-login
- Roles permitem controle granular de acesso
- Guards reutilizáveis em toda a aplicação

### Negativas

- JWT não pode ser revogado sem blacklist (Redis)
- Tamanho do payload JWT aumenta com claims
