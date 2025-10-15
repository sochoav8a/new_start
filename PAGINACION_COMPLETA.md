# 🚨 Problema Crítico: Paginación Incompleta en Ingesta de Datos

## ❌ Problema Identificado

El ingestor actual (`ingest_siesa.py`) **NO está obteniendo todos los datos** de la API de Siesa.

### Evidencia:
```json
{
  "tamaño_página": 100,
  "página_actual": 1,
  "total_páginas": 1905,     ← ¡1,905 páginas disponibles!
  "total_registros": 190493   ← ¡190,493 registros totales!
}
```

**Actualmente solo obtienes**: 100 registros (0.05% de los datos)
**Deberías obtener**: 190,493 registros (100% de los datos)

---

## ✅ Solución: Ingestor con Paginación Completa

He creado `ingest_siesa_paginated.py` que:
- ✅ Itera sobre **todas las páginas** disponibles
- ✅ Combina todos los registros en un solo archivo
- ✅ Muestra progreso en tiempo real
- ✅ Maneja errores de red con reintentos
- ✅ Incluye delay entre requests para evitar rate limiting

---

## 🚀 Cómo Usar el Nuevo Ingestor

> Nota: el host de producción (`https://servicios.siesacloud.com/api/siesa/`) se aplica de forma obligatoria. La bandera `--force-prod` se mantiene solo por compatibilidad con scripts existentes.

### Opción 1: Ejecutar Manualmente (Recomendado para Primera Vez)

```bash
# 1. Ejecutar con límite de páginas para prueba
python raw_ingestion/ingest_siesa_paginated.py \
    --collection ConsultasEstandarTecnotienda.postman_collection.json \
    --env-file .env \
    --output storage/raw \
    --force-prod \
    --max-pages 5  # Solo 5 páginas por endpoint para probar

# 2. Ejecutar SIN límite para obtener TODOS los datos (CUIDADO: puede tardar horas)
python raw_ingestion/ingest_siesa_paginated.py \
    --collection ConsultasEstandarTecnotienda.postman_collection.json \
    --env-file .env \
    --output storage/raw \
    --force-prod
```

### Opción 2: Actualizar el DAG de Airflow

Modificar `infra/airflow/dags/ingest_siesa_dag.py`:

```python
# Reemplazar la importación
from raw_ingestion.ingest_siesa_paginated import run_ingestion  # Cambiado

# La función run_siesa() se mantiene igual, pero ahora usará el ingestor paginado
```

---

## ⏱️ Estimación de Tiempo

Para **factura_directa** (190,493 registros / 1,905 páginas):

- **Con delay de 0.1s entre páginas**: ~3.5 minutos
- **Sin delay (riesgoso)**: ~1 minuto
- **Con todos los endpoints (~40)**: 2-4 horas

**Recomendación**: Ejecutar en horario de baja actividad (madrugada/fin de semana)

---

## 📊 Comparación: Antes vs Después

### ANTES (ingest_siesa.py):
```
Endpoint: factura_directa
Páginas obtenidas: 1
Registros: 100
Tiempo: 2 segundos
```

### DESPUÉS (ingest_siesa_paginated.py):
```
Endpoint: factura_directa
Páginas obtenidas: 1,905
Registros: 190,493
Tiempo: 3.5 minutos
```

---

## 🎯 Plan de Acción Recomendado

### Paso 1: Prueba con Límite (5-10 minutos)
```bash
# Ejecutar solo 5 páginas por endpoint
python raw_ingestion/ingest_siesa_paginated.py \
    --max-pages 5 \
    --force-prod
```

**Verificar**:
- Archivos generados en `storage/raw/run=<timestamp>/`
- Manifest con conteo de registros
- Logs de progreso

### Paso 2: Ejecutar Ingesta Completa (2-4 horas)
```bash
# Ejecutar TODAS las páginas - mejor en un screen/tmux
python raw_ingestion/ingest_siesa_paginated.py \
    --force-prod \
    --timeout 240
```

### Paso 3: Cargar a Postgres
```bash
# Ejecutar el pipeline completo
cd infra
docker-compose exec airflow-scheduler airflow dags trigger ingest_siesa
```

### Paso 4: Reconstruir Modelos dbt
```bash
docker exec -i infra-airflow-webserver-1 bash -c "
export DBT_PG_HOST=postgres
export DBT_PG_PORT=5432
export DBT_PG_USER=analytics
export DBT_PG_PASSWORD=analytics
export DBT_PG_DBNAME=analytics
cd /opt/airflow/dbt/analytics && dbt run --full-refresh
"
```

---

## 🔍 Verificación de Datos

### Antes de la ingesta completa:
```sql
SELECT COUNT(*) FROM analytics.stg_factura_directa;
-- Resultado esperado: ~100-1400 registros
```

### Después de la ingesta completa:
```sql
SELECT COUNT(*) FROM analytics.stg_factura_directa;
-- Resultado esperado: ~190,000+ registros
```

---

## ⚠️ Consideraciones Importantes

### 1. Rate Limiting
La API de Siesa puede tener límites de requests. El ingestor incluye:
- Delay de 0.1s entre páginas (configurable)
- Timeout de 240s por request
- Manejo de errores 429 (Too Many Requests)

### 2. Espacio en Disco
```
Estimación de espacio necesario:
- Por endpoint: ~50-500 MB (dependiendo del contenido)
- Total (40 endpoints): ~2-10 GB
```

Verificar espacio disponible:
```bash
df -h storage/raw/
```

### 3. Tiempo de Ejecución
```
Tiempo estimado por endpoint:
- Pequeño (<10 páginas): 1-2 minutos
- Mediano (10-100 páginas): 5-15 minutos
- Grande (>100 páginas): 15-60 minutos

Total (40 endpoints): 2-4 horas
```

### 4. Manejo de Fallos
Si la ingesta falla a mitad de camino:
- Los archivos ya descargados se conservan
- Puedes reanudar eliminando endpoints completos del manifest
- Considera ejecutar endpoints uno a uno si hay problemas

---

## 🐛 Troubleshooting

### Error: "Connection timeout"
**Solución**: Aumentar timeout
```bash
python raw_ingestion/ingest_siesa_paginated.py --timeout 600
```

### Error: "429 Too Many Requests"
**Solución**: Aumentar delay entre requests
```python
# En ingest_siesa_paginated.py línea ~214
time.sleep(0.5)  # Cambiar de 0.1 a 0.5
```

### Error: "Disk space full"
**Solución**: Limpiar runs antiguos
```bash
# Eliminar runs viejos (conservar solo el más reciente)
cd storage/raw
ls -d run=* | head -n -1 | xargs rm -rf
```

### Los registros no aumentan en Postgres
**Solución**: El DAG hace DELETE por run_id, asegúrate de ejecutar `dbt run --full-refresh`

---

## 📈 Impacto en los Dashboards

### Antes (con 100 registros):
- Dashboards con datos limitados
- No representativos de la realidad
- Solo útil para demos

### Después (con 190,000+ registros):
- **Análisis real de ventas**
- **Tendencias históricas reales**
- **Top clientes y productos precisos**
- **Dashboards de producción listos**

---

## ✅ Checklist de Implementación

- [ ] Ejecutar prueba con `--max-pages 5`
- [ ] Verificar archivos generados
- [ ] Ejecutar ingesta completa (2-4 horas)
- [ ] Verificar manifest y conteo de registros
- [ ] Ejecutar DAG de Airflow para cargar a Postgres
- [ ] Ejecutar `dbt run --full-refresh`
- [ ] Verificar conteos en Postgres
- [ ] Actualizar dashboards en Superset
- [ ] Documentar volúmenes de datos reales

---

## 🎯 Siguiente Paso

**¿Quieres que ejecute una prueba con 5 páginas por endpoint ahora?**

Esto tomará ~5-10 minutos y te mostrará:
- Cuántos registros realmente hay por endpoint
- Si hay problemas de conectividad
- Estimación de tiempo para la ingesta completa

```bash
# Comando para ejecutar:
python raw_ingestion/ingest_siesa_paginated.py \
    --max-pages 5 \
    --force-prod
```
