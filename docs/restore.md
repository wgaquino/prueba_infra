# Restore PostgreSQL

Procedimiento básico para restaurar la base de datos desde un backup `.dump`
generado con `pg_dump`, dentro del contenedor Docker de PostgreSQL.

---

## 1. Ver backups disponibles

```bash
docker exec -it pg_mvp bash -lc "ls -lh /backups/*.dump"
```

## 2. Seleccionar el backup más reciente
```bash
docker exec -it pg_mvp bash -lc '
D=$(ls -t /backups/*.dump | head -n 1)
echo $D
'
```

## 3. Recrear base de datos destino
```bash
docker exec -it pg_mvp bash -lc '
psql -U app -d postgres -c "DROP DATABASE IF EXISTS payments_restore;"
psql -U app -d postgres -c "CREATE DATABASE payments_restore;"
'
```

## 4. Ejecutar restore
```bash
docker exec -it pg_mvp bash -lc '
D=$(ls -t /backups/*.dump | head -n 1)
pg_restore -U app -d payments_restore --clean --if-exists "$D"
'
```

## 5. Verificación
Tablas   restauradas:
```bash
docker exec -it pg_mvp psql -U app -d payments_restore -c "\dt"
```

Conteo de transacciones:
```bash
docker exec -it pg_mvp psql -U app -d payments_restore -c "select count(*) from txn;"
```

Resultado esperado:  1000000