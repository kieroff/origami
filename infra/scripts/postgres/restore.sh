#!/usr/bin/env bash
set -e

FILE=$1
CONTAINER=origami-postgres
DB=origamidb
USER=origami

if [ -z "$FILE" ]; then
  echo "Usage: restore.sh <backup-file>"
  exit 1
fi

docker cp "$FILE" $CONTAINER:/tmp/restore.dump

docker exec $CONTAINER dropdb -U $USER --if-exists $DB
docker exec $CONTAINER createdb -U $USER $DB

docker exec $CONTAINER pg_restore \
  -U $USER \
  -d $DB \
  --clean \
  /tmp/restore.dump

echo "Restore completed from $FILE"
