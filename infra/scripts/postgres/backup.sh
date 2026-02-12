#!/usr/bin/env bash
set -e

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR=./infra/backup/postgres
CONTAINER=origami-postgres
DB=origamidb
USER=origami

mkdir -p $BACKUP_DIR

docker exec $CONTAINER pg_dump \
  -U $USER \
  -F c \
  -f /tmp/origami_$TIMESTAMP.dump \
  $DB

docker cp \
  $CONTAINER:/tmp/origami_$TIMESTAMP.dump \
  $BACKUP_DIR/origami_$TIMESTAMP.dump

echo "Backup created: $BACKUP_DIR/origami_$TIMESTAMP.dump"
