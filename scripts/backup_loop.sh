#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:=pg_mvp}"
: "${PGPORT:=5432}"
: "${PGUSER:=app}"
: "${PGPASSWORD:=app}"
: "${PGDATABASE:=payments}"
: "${BACKUP_EVERY_SECONDS:=3600}"

echo "[backup_runner] started"
echo "[backup_runner] target: host=${PGHOST} db=${PGDATABASE} user=${PGUSER} every=${BACKUP_EVERY_SECONDS}s"

while true; do
  TS="$(date -u +%Y%m%dT%H%M%SZ)"
  OUT="/backups/${PGDATABASE}_${TS}.dump"

  echo "[backup_runner] dumping to ${OUT}"
  pg_dump -h "${PGHOST}" -p "${PGPORT}" -U "${PGUSER}" -d "${PGDATABASE}" -F c -Z 6 -f "${OUT}"
  echo "[backup_runner] done"
  ls -lh /backups | tail -n 5 || true

  sleep "${BACKUP_EVERY_SECONDS}"
done
