# Load Testing — Origami ERP

## Pré-requisitos

1. Instalar [k6](https://k6.io/docs/get-started/installation/)
2. API rodando localmente em `localhost:3000`
3. Usuário admin criado no banco

## Executar

```bash
# Teste básico
k6 run api-load-test.js

# Com URL customizada
k6 run -e API_URL=https://api.origami.app/api/v1 api-load-test.js

# Exportar para Grafana Cloud
k6 run --out cloud api-load-test.js
```

## Thresholds

| Métrica        | Limite  |
| -------------- | ------- |
| p95 latência   | < 500ms |
| Taxa de erro   | < 10%   |
| Login duration | < 1s    |

## Cenários

O teste executa os seguintes estágios:

1. **Ramp-up** (30s): 0 → 10 VUs
2. **Sustain** (1min): 50 VUs constantes
3. **Peak** (30s): 100 VUs
4. **Ramp-down** (30s): 100 → 0 VUs
