# Tuning (PostgreSQL)

Se ajustaron algunos parámetros básicos en el servicio `postgres` del docker-compose para mejorar rendimiento en carga/ETL.

## Parámetros

- shared_buffers=256MB
- work_mem=16MB
- wal_compression=on
- max_wal_size=1GB
- checkpoint_timeout=10min
- log_min_duration_statement=250ms

## Validación rápida

Ver valores activos:

```bash
docker exec -it pg_mvp psql -U app -d payments -c "SHOW shared_buffers;"
docker exec -it pg_mvp psql -U app -d payments -c "SHOW work_mem;"
docker exec -it pg_mvp psql -U app -d payments -c "SHOW wal_compression;"
docker exec -it pg_mvp psql -U app -d payments -c "SHOW max_wal_size;"
docker exec -it pg_mvp psql -U app -d payments -c "SHOW checkpoint_timeout;"
```