# Alertas - PostgreSQL

## Objetivo

Contar con una alerta básica que indique cuando la base de datos o su exporter
dejan de estar disponibles.

---

## Alerta configurada

**Nombre:** `PostgresExporterDown`  
**Herramienta:** Prometheus  
**Archivo:** `alert.rules.yml`

La alerta se activa cuando Prometheus no puede scrapear el servicio
`postgres_exporter`.

---

## Regla de alerta

```yaml
- alert: PostgresExporterDown
  expr: up{job="postgres_exporter"} == 0
  for: 10s
  labels:
    severity: critical
  annotations:
    summary: postgres_exporter DOWN
    description: Prometheus no puede scrapear postgres_exporter
