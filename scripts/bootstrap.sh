#!/usr/bin/env bash
set -euo pipefail

echo "== Bootstrap starting =="

COMPOSE_FILE="${COMPOSE_FILE:-compose/docker-compose.yml}"

echo "== Waiting for postgres =="
until docker exec pg_mvp pg_isready -U app >/dev/null 2>&1; do
  sleep 1
done

echo "== Reset schema (idempotent run) =="
docker exec -i pg_mvp psql -U app -d payments -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"


echo "== Applying migrations =="
docker exec -i pg_mvp psql -U app -d payments < db/migrations/001_init_schema.sql
docker exec -i pg_mvp psql -U app -d payments < db/migrations/002_seed_data.sql
docker exec -i pg_mvp psql -U app -d payments < db/migrations/003_etl_tables.sql

echo "== Queue kickoff =="
./scripts/queue_kickoff.sh || echo "Queue kickoff skipped"

wait_count () {
  local label="$1"
  local sql="$2"
  local target="$3"

  for i in {1..300}; do
    val=$(docker exec -i pg_mvp psql -U app -d payments -tAc "$sql" | tr -d '[:space:]')
    echo "  $label=$val"
    if [ "${val:-0}" -ge "$target" ]; then
      return 0
    fi
    sleep 2
  done

  echo "TIMEOUT waiting for $label"
  return 1
}

echo "== Waiting for ETL results in DB =="
for i in {1..120}; do
  stage=$(docker exec -t pg_mvp psql -U app -d payments -Atc "select count(*) from txn_stage;")
  clean=$(docker exec -t pg_mvp psql -U app -d payments -Atc "select count(*) from txn_clean;")
  agg=$(docker exec -t pg_mvp psql -U app -d payments -Atc "select count(*) from txn_agg_merchant_daily;")

  echo "stage=$stage clean=$clean agg=$agg"
  if [ "$stage" -ge 1000000 ] && [ "$clean" -ge 1000000 ] && [ "$agg" -gt 0 ]; then
    echo "== ETL OK =="
    break
  fi
  sleep 2
done
