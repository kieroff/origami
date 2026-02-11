# ─────────────────────────────────────────────────────────────
# Módulo: Databases (PostgreSQL RDS + ElastiCache Redis)
# Provider: AWS (troque para azurerm_postgresql_flexible_server
#           / google_sql_database_instance para Azure/GCP)
# ─────────────────────────────────────────────────────────────

# ── Senha do PostgreSQL ──────────────────────────────────────

resource "random_password" "postgres" {
  length  = 32
  special = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# ── RDS PostgreSQL ───────────────────────────────────────────

resource "aws_db_instance" "postgres" {
  identifier = "${var.name_prefix}-postgres"

  engine         = "postgres"
  engine_version = var.postgres_version
  instance_class = var.postgres_instance_class

  allocated_storage     = var.postgres_allocated_storage
  max_allocated_storage = var.postgres_allocated_storage * 2
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.postgres_default_db
  username = var.postgres_username
  password = random_password.postgres.result

  multi_az               = var.postgres_multi_az
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [var.database_security_group_id]

  backup_retention_period = var.is_production ? 30 : 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  deletion_protection       = var.is_production
  skip_final_snapshot       = !var.is_production
  final_snapshot_identifier = var.is_production ? "${var.name_prefix}-postgres-final" : null

  performance_insights_enabled = var.is_production
  monitoring_interval          = var.is_production ? 60 : 0

  parameter_group_name = aws_db_parameter_group.postgres.name

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-postgres"
  })

  lifecycle {
    ignore_changes = [password]
  }
}

resource "aws_db_parameter_group" "postgres" {
  family = "postgres${split(".", var.postgres_version)[0]}"
  name   = "${var.name_prefix}-postgres-params"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = var.is_production ? "1000" : "500"
  }

  parameter {
    name  = "shared_preload_libraries"
    value = "pg_stat_statements"
  }

  tags = var.tags
}

# ── Senha do Redis ───────────────────────────────────────────

resource "random_password" "redis" {
  length  = 32
  special = false
}

# ── ElastiCache Redis ────────────────────────────────────────

resource "aws_elasticache_replication_group" "redis" {
  replication_group_id = "${var.name_prefix}-redis"
  description          = "Harpia ERP Redis cluster"

  engine         = "redis"
  engine_version = var.redis_version
  node_type      = var.redis_node_type
  port           = 6379

  num_cache_clusters = var.redis_num_cache_nodes

  subnet_group_name  = var.elasticache_subnet_group_name
  security_group_ids = [var.database_security_group_id]

  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  auth_token                 = random_password.redis.result

  automatic_failover_enabled = var.redis_num_cache_nodes > 1
  multi_az_enabled           = var.redis_num_cache_nodes > 1

  snapshot_retention_limit = var.is_production ? 7 : 1
  snapshot_window          = "02:00-03:00"
  maintenance_window       = "sun:03:00-sun:04:00"

  parameter_group_name = aws_elasticache_parameter_group.redis.name

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-redis"
  })

  lifecycle {
    ignore_changes = [auth_token]
  }
}

resource "aws_elasticache_parameter_group" "redis" {
  family = "redis${replace(var.redis_version, "/\\.\\d+$/", "")}"
  name   = "${var.name_prefix}-redis-params"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  tags = var.tags
}

# ── SSM Parameters (armazenar credentials de forma segura) ──

resource "aws_ssm_parameter" "postgres_url" {
  name  = "/${var.name_prefix}/database/postgres-url"
  type  = "SecureString"
  value = "postgresql://${var.postgres_username}:${random_password.postgres.result}@${aws_db_instance.postgres.endpoint}/${var.postgres_default_db}?schema=public"

  tags = var.tags
}

resource "aws_ssm_parameter" "redis_url" {
  name  = "/${var.name_prefix}/database/redis-url"
  type  = "SecureString"
  value = "rediss://:${random_password.redis.result}@${aws_elasticache_replication_group.redis.primary_endpoint_address}:6379"

  tags = var.tags
}

resource "aws_ssm_parameter" "redis_password" {
  name  = "/${var.name_prefix}/database/redis-password"
  type  = "SecureString"
  value = random_password.redis.result

  tags = var.tags
}
