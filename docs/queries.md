# Queries y Análisis

Consultas básicas para validar integridad y desempeño del esquema de pagos.

## Conteo de transacciones

```bash
docker exec -it pg_mvp psql -U app -d payments -c "
SELECT count(*) FROM txn;
"
```

Resultado esperado: ~1,000,000 registros.

##  Consulta por rango temporal
```bash
docker exec -it pg_mvp psql -U app -d payments -c "
EXPLAIN ANALYZE
SELECT count(*)
FROM txn
WHERE ts >= '2025-02-01'
AND ts <  '2025-03-01';
"
"
```

## Consulta por merchant y fecha
```bash
docker exec -it pg_mvp psql -U app -d payments -c "
EXPLAIN ANALYZE
SELECT sum(amount)
FROM txn
WHERE merchant_id = 1
AND ts >= '2025-01-01'
AND ts <  '2025-04-01';
"
```
