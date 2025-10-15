# 📊 Guía Paso a Paso: Dashboard Comercial Básico en Superset

## 🎯 Objetivo
Crear un dashboard comercial con 4 componentes principales:
1. **KPI Cards**: Ventas mes actual vs mes anterior
2. **Bar Chart**: Top 10 clientes
3. **Bar Chart**: Top 10 productos
4. **Line Chart**: Tendencia mensual (últimos 6 meses)

---

## 📋 Pre-requisitos
- ✅ Superset corriendo en http://localhost:8088
- ✅ Vista `vw_ventas_dashboard` creada en dbt
- ✅ Queries SQL preparadas en `dashboard_comercial_queries.sql`

---

## 🚀 PASO 1: Conectar Base de Datos en Superset

### 1.1 Acceder a Superset
```bash
# Superset debería estar corriendo en:
http://localhost:8088

# Usuario por defecto (verificar en tu .env):
# username: admin
# password: admin
```

### 1.2 Agregar Database Connection
1. Ve a **Settings** → **Database Connections**
2. Click en **+ Database**
3. Selecciona **PostgreSQL**
4. Configura:
   ```
   Display Name: Analytics Postgres
   SQLAlchemy URI: postgresql://analytics:analytics@postgres:5432/analytics
   ```
5. Click **Test Connection**
6. Si es exitoso, click **Connect**

---

## 📊 PASO 2: Crear Dataset

### 2.1 Agregar la Vista como Dataset
1. Ve a **Data** → **Datasets**
2. Click en **+ Dataset**
3. Selecciona:
   - **Database**: Analytics Postgres
   - **Schema**: analytics
   - **Table**: vw_ventas_dashboard
4. Click **Add**

### 2.2 Configurar Columnas del Dataset
1. En la lista de Datasets, busca `vw_ventas_dashboard`
2. Click en el ícono de **Edit** (lápiz)
3. Ve a la pestaña **Columns**
4. Configura las columnas importantes:

   **sale_date**:
   - Column Name: `sale_date`
   - Is Temporal: ✅ Check
   - Datetime Format: Leave default

   **net_value**:
   - Column Name: `net_value`
   - Is Numeric: ✅ Check
   - Expression: `net_value`

   **customer_name**:
   - Column Name: `customer_name`
   - Is Dimension: ✅ Check

5. Click **Save**

---

## 📈 PASO 3: Crear las Visualizaciones (Charts)

### 3.1 KPI: Ventas Mes Actual vs Mes Anterior

#### Crear Chart
1. Ve a **Charts** → **+ Chart**
2. Selecciona:
   - **Dataset**: vw_ventas_dashboard
   - **Chart Type**: **Big Number with Trendline**
3. Click **Create New Chart**

#### Configurar Chart
En el panel de configuración:

**DATA Tab**:
- **Metric**:
  - Click **Simple** → **Custom SQL**
  - Nombre: `Ventas Mes Actual`
  - SQL:
    ```sql
    SUM(CASE
        WHEN sale_date >= DATE_TRUNC('month', CURRENT_DATE)
        THEN net_value
        ELSE 0
    END)
    ```

**CUSTOMIZE Tab**:
- **Number Format**: `$,.2f` (formato moneda)
- **Subheader**: `vs Mes Anterior`

- **Comparison Metric**:
  - Nombre: `Ventas Mes Anterior`
  - SQL:
    ```sql
    SUM(CASE
        WHEN sale_date >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '1 month'
        AND sale_date < DATE_TRUNC('month', CURRENT_DATE')
        THEN net_value
        ELSE 0
    END)
    ```

4. Click **Update Chart**
5. Click **Save** → Nombre: `KPI - Ventas Mes vs Mes Anterior`

---

### 3.2 Bar Chart: Top 10 Clientes

#### Crear Chart
1. Ve a **Charts** → **+ Chart**
2. Selecciona:
   - **Dataset**: vw_ventas_dashboard
   - **Chart Type**: **Bar Chart**
3. Click **Create New Chart**

#### Configurar Chart
**QUERY Tab**:
- **Dimensions**: `customer_name`
- **Metrics**:
  - Click **Simple** → Selecciona `SUM(net_value)`
  - Renombrar a: `Ventas Totales`
- **Filters**:
  - Column: `sale_date`
  - Operator: `>= (greater than or equal)`
  - Value: `30 days ago` (usar relative date)
- **Row Limit**: `10`
- **Sort By**: `Ventas Totales DESC`

**CUSTOMIZE Tab**:
- **Chart Title**: `Top 10 Clientes - Últimos 30 Días`
- **X Axis**: Ventas Totales
- **Y Axis Label**: Cliente
- **Show Values**: ✅ Check
- **Number Format**: `$,.0f`
- **Color Scheme**: `supersetColors`

4. Click **Update Chart**
5. Click **Save** → Nombre: `Top 10 Clientes por Ventas`

---

### 3.3 Bar Chart: Top 10 Productos

#### Crear Chart
1. Ve a **Charts** → **+ Chart**
2. Selecciona:
   - **Dataset**: vw_ventas_dashboard
   - **Chart Type**: **Bar Chart**
3. Click **Create New Chart**

#### Configurar Chart
**QUERY Tab**:
- **Dimensions**: `item_reference`
- **Metrics**:
  - `SUM(net_value)` → Renombrar: `Valor Total`
  - `SUM(quantity)` → Renombrar: `Unidades Vendidas`
- **Filters**:
  - Column: `sale_date`
  - Operator: `>= (greater than or equal)`
  - Value: `90 days ago`
- **Row Limit**: `10`
- **Sort By**: `Valor Total DESC`

**CUSTOMIZE Tab**:
- **Chart Title**: `Top 10 Productos - Últimos 90 Días`
- **X Axis Label**: Valor Total
- **Y Axis Label**: Producto
- **Show Values**: ✅ Check
- **Number Format**: `$,.0f`

4. Click **Update Chart**
5. Click **Save** → Nombre: `Top 10 Productos por Ventas`

---

### 3.4 Line Chart: Tendencia Mensual

#### Crear Chart
1. Ve a **Charts** → **+ Chart**
2. Selecciona:
   - **Dataset**: vw_ventas_dashboard
   - **Chart Type**: **Line Chart**
3. Click **Create New Chart**

#### Configurar Chart
**QUERY Tab**:
- **Time Column**: `sale_date`
- **Time Grain**: `Month`
- **Metrics**:
  - `SUM(net_value)` → Renombrar: `Ventas Totales`
  - `COUNT(DISTINCT customer_name)` → Renombrar: `Clientes Únicos`
  - `COUNT(*)` → Renombrar: `Transacciones`
- **Filters**:
  - Column: `sale_date`
  - Operator: `>= (greater than or equal)`
  - Value: `6 months ago`

**CUSTOMIZE Tab**:
- **Chart Title**: `Tendencia de Ventas - Últimos 6 Meses`
- **X Axis**: Mes
- **Y Axis Label**: Valor
- **Show Legend**: ✅ Check
- **Line Style**: Smooth
- **Show Markers**: ✅ Check
- **Number Format**: `$,.0f` (para Ventas Totales)

4. Click **Update Chart**
5. Click **Save** → Nombre: `Tendencia Mensual de Ventas`

---

## 🎨 PASO 4: Crear el Dashboard

### 4.1 Crear Dashboard Nuevo
1. Ve a **Dashboards** → **+ Dashboard**
2. Nombre: `Dashboard Comercial - Vista Ejecutiva`
3. Click **Save**

### 4.2 Agregar Charts al Dashboard
1. Click en **Edit Dashboard** (ícono de lápiz)
2. Arrastra los charts desde el panel lateral:
   - `KPI - Ventas Mes vs Mes Anterior`
   - `Top 10 Clientes por Ventas`
   - `Top 10 Productos por Ventas`
   - `Tendencia Mensual de Ventas`

### 4.3 Organizar Layout Sugerido

```
┌─────────────────────────────────────────────────┐
│  KPI - Ventas Mes vs Mes Anterior              │
│  (Big Number - ancho completo)                  │
└─────────────────────────────────────────────────┘

┌──────────────────────┬──────────────────────────┐
│  Top 10 Clientes     │  Top 10 Productos        │
│  (Bar Chart)         │  (Bar Chart)             │
│                      │                          │
│  50% width           │  50% width               │
└──────────────────────┴──────────────────────────┘

┌─────────────────────────────────────────────────┐
│  Tendencia Mensual de Ventas                    │
│  (Line Chart - ancho completo)                  │
│                                                 │
└─────────────────────────────────────────────────┘
```

### 4.4 Agregar Filtros Globales
1. Click en **Filters** (ícono de embudo)
2. Agregar filtros:
   - **Date Range**: `sale_date` (permite filtrar por rango de fechas)
   - **Customer**: `customer_name` (filtrar por cliente específico)

### 4.5 Guardar Dashboard
1. Click **Save** en la esquina superior derecha
2. Activar **Auto Refresh**: 5 minutos (opcional)

---

## 🎯 PASO 5: Métricas Adicionales Opcionales

Si quieres agregar más visualizaciones, aquí hay ideas:

### 5.1 KPI Cards Adicionales
Crear **Big Number** charts para:
- Total Transacciones del Mes
- Clientes Activos del Mes
- Ticket Promedio
- Valor Promedio por Cliente

### 5.2 Tabla de Análisis de Crecimiento
Usar **Table Chart** con la query #7 de `dashboard_comercial_queries.sql`

### 5.3 Pie Chart: Distribución por Rango de Valor
Usar **Pie Chart** con la query #8

---

## ✅ Checklist Final

- [ ] Base de datos conectada en Superset
- [ ] Dataset `vw_ventas_dashboard` agregado
- [ ] Columnas configuradas correctamente
- [ ] 4 charts creados y guardados
- [ ] Dashboard creado con los 4 charts
- [ ] Layout organizado
- [ ] Filtros globales agregados
- [ ] Dashboard guardado y publicado

---

## 🐛 Troubleshooting

### Error: "Cannot connect to database"
- Verificar que Superset y Postgres estén en la misma red Docker
- Usar `postgres` como hostname (no `localhost`)
- Verificar credenciales: `analytics:analytics`

### Error: "Table not found"
- Ejecutar `dbt run --models vw_ventas_dashboard` para crear la vista
- Verificar que el schema sea `analytics`
- Refrescar la lista de tablas en Superset

### Los datos no se ven
- Verificar filtros de fecha
- Ejecutar queries SQL directamente en Superset (SQL Lab)
- Verificar que hay datos en la vista: `SELECT COUNT(*) FROM analytics.vw_ventas_dashboard`

### Performance lento
- Agregar índices en `sale_date` y `customer_name`
- Materializar `vw_ventas_dashboard` como tabla en lugar de vista
- Configurar cache en Superset

---

## 📚 Recursos Adicionales

**Documentación Superset:**
- Charts: https://superset.apache.org/docs/creating-charts-dashboards/creating-your-first-dashboard
- SQL Lab: https://superset.apache.org/docs/using-superset/sql-lab

**Queries SQL Pre-hechas:**
Ver archivo `dashboard_comercial_queries.sql` para queries adicionales

---

## 🎉 ¡Listo!

Tu Dashboard Comercial Básico está completo. Ahora puedes:
1. Compartir el dashboard con tu equipo
2. Programar reportes automáticos por email
3. Exportar a PDF
4. Agregar más visualizaciones según necesites

**Tiempo estimado total: 2-3 horas** ⏱️
