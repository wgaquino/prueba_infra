# Bench / Pruebas de Carga

Pruebas básicas para validar comportamiento del sistema bajo carga simple.

## Conteo completo de transacciones

```bash
docker exec -it pg_mvp psql -U app -d payments -c "
SELECT count(*) FROM txn;
"
```

## Consulta filtrada por partición
```bash
docker exec -it pg_mvp psql -U app -d payments -c "
EXPLAIN ANALYZE
SELECT count(*)
FROM txn
WHERE ts >= '2025-02-01'
AND ts <  '2025-03-01';
"
```

## Consulta por merchant + fecha 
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