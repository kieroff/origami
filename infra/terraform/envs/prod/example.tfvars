# ─────────────────────────────────────────────────────────────
# Harpia ERP — Exemplo de tfvars para deploy
# Copie este arquivo e ajuste:
#   cp example.tfvars terraform.tfvars
# ─────────────────────────────────────────────────────────────

# O grafana_admin_password é obrigatório em prod.
# Em dev/staging pode ser omitido (usa default do chart).
grafana_admin_password = "CHANGE_ME_strong_password_here"
