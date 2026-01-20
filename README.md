# Prueba Técnica – Infraestructura ETL con PostgreSQL + RabbitMQ (MVP)

## Objetivo
Implementar un MVP reproducible en Docker Compose que incluya:
- PostgreSQL con particionado mensual para transacciones
- Mensajería con RabbitMQ para orquestar ETL (stage → clean → agg)
- Observabilidad con Prometheus + Grafana

---

## Arquitectura (Docker Compose)
Servicios:
- **postgres** (DB payments)
- **rabbitmq** (broker + UI)
- **etl_worker** (Python worker consume cola `etl_jobs`)
- **postgres_exporter** → **prometheus**
- **grafana**

---

## Requisitos
- Docker Desktop + Docker Compose
- PowerShell (Windows)

---

## Ejecución

### 1) Levantar infraestructura
```powershell
docker compose up -d --build
```
---

### 2) Crear esquema y particiones
```powershell
Get-Content .\db\migrations\001_init_schema.sql | docker exec -i pg_mvp psql -U app -d payments
```
---

### 3) Insertar datos de prueba (+-300k transacciones)
```powershell
Get-Content .\db\migrations\002_seed_data.sql | docker exec -i pg_mvp psql -U app -d payments
```
---

### 4) Crear tablas ETL
```powershell
Get-Content .\db\migrations\003_etl_tables.sql | docker exec -i pg_mvp psql -U app -d payments
```
---

### 5) Encolar jobs ETL (stage > clean > agg)
```powershell
.\scripts\enqueue.ps1
```

## Validación rápida

### 1) Conteos ETL
```powershell
docker exec -it pg_mvp psql -U app -d payments -c "select count(*) from txn_stage;"
docker exec -it pg_mvp psql -U app -d payments -c "select count(*) from txn_clean;"
docker exec -it pg_mvp psql -U app -d payments -c "select count(*) from txn_agg_merchant_daily;"

```

---

### 2) Logs del worker
```powershell
docker logs --tail 200 etl_worker_mvp
```

---

### 3) URLS
- RabbitMQ UI: http://localhost:15672 (guest / guest)
- Prometheus: http://localhost:9090
- Grafana: http://localhost:3000 (admin / admin)

---

## Decisiones técnicas

- La tabla `txn` está particionada por `RANGE(ts)` en particiones mensuales para permitir **partition pruning** en consultas por rango de fechas.
- Se utilizan **foreign keys con ON DELETE CASCADE** para mantener integridad referencial y facilitar limpieza de datos.
- El proceso ETL es **event-driven**, orquestado con RabbitMQ, encadenando los pasos `stage > clean > agg`.
- Los mensajes se publican utilizando la **RabbitMQ Management HTTP API**, ya que `rabbitmqadmin` en entornos Windows/PowerShell puede mutar el payload JSON. Esta aproximación sigue utilizando RabbitMQ como broker y garantiza la entrega de mensajes válidos.
