#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

DB_CONTAINER="${DB_CONTAINER:-pg_mvp}"
DB_NAME="${DB_NAME:-payments}"
DB_USER="${DB_USER:-app}"

TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="/backups/${DB_NAME}_${TS}.dump"

echo "== Backup starting =="
echo "Container: ${DB_CONTAINER} DB: ${DB_NAME} User: ${DB_USER}"
echo "Output (container path): ${OUT}"

docker exec -t "${DB_CONTAINER}" pg_dump -U "${DB_USER}" -d "${DB_NAME}" -F c -Z 6 -f "${OUT}"

echo "== Backup DONE =="
docker exec -t "${DB_CONTAINER}" bash -lc "ls -lh /backups | tail -n 20"

