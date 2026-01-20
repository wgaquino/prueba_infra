#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

DB_CONTAINER="${DB_CONTAINER:-pg_mvp}"
DB_USER="${DB_USER:-app}"
SRC_DB="${SRC_DB:-payments}"
RESTORE_DB="${RESTORE_DB:-payments_restore}"
DUMP_PATH="${1:-}"

if [[ -z "${DUMP_PATH}" ]]; then
  echo "Usage: ./scripts/restore.sh /backups/<file>.dump"
  exit 1
fi

echo "== Restore starting =="
echo "Container: ${DB_CONTAINER} User: ${DB_USER}"
echo "Dump: ${DUMP_PATH}"
echo "Target DB: ${RESTORE_DB}"

# Recreate DB (en comandos separados para evitar transaction block)
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d postgres -c "DROP DATABASE IF EXISTS ${RESTORE_DB};"
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d postgres -c "CREATE DATABASE ${RESTORE_DB};"

# Restore
docker exec -t "${DB_CONTAINER}" pg_restore -U "${DB_USER}" -d "${RESTORE_DB}" "${DUMP_PATH}"

# Verification
echo "== Restore verification =="
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${RESTORE_DB}" -c "select count(*) as txns from txn;"
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${RESTORE_DB}" -c "select count(*) as stage from txn_stage;"
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${RESTORE_DB}" -c "select count(*) as clean from txn_clean;"
docker exec -t "${DB_CONTAINER}" psql -U "${DB_USER}" -d "${RESTORE_DB}" -c "select count(*) as agg from txn_agg_merchant_daily;"

echo "== Restore DONE =="
