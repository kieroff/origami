#!/usr/bin/env bash
set -e

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR=./infra/backup/postgres
CONTAINER=evania-postgres
DB=evaniadb
USER=evania

mkdir -p $BACKUP_DIR

docker exec $CONTAINER pg_dump \
  -U $USER \
  -F c \
  -f /tmp/evania_$TIMESTAMP.dump \
  $DB

docker cp \
  $CONTAINER:/tmp/evania_$TIMESTAMP.dump \
  $BACKUP_DIR/evania_$TIMESTAMP.dump

echo "Backup created: $BACKUP_DIR/evania_$TIMESTAMP.dump"
