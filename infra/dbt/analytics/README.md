# dbt Analytics Project

This project models the data ingested from Siesa through the Airflow pipeline.

## Structure

- `models/staging`: views that flatten the `stg.raw_*` JSON payloads produced by the ingestion DAG.
- `models/marts`: business-friendly models built on top of the staging layer for reporting in Superset.

## Key Models

### Staging

| Model | Description |
| --- | --- |
| `stg_companias` | Companies master data (id, name, NIT, status). |
| `stg_bodegas` | Warehouses with inventory control flags. |
| `stg_cxc_general` | Accounts receivable documents with credit/debit amounts. |
| `stg_documentos_nomina` | Non-working time entries from payroll. |
| `stg_terceros` | Customers/Suppliers/Employees master data. |
| `stg_factura_directa` | Direct invoice detail lines with monetary values. |
| `stg_ventas_pedidos` | Sales order headers and financial totals. |
| `stg_ventas_notas` | Credit/debit notes and line amounts. |
| `stg_reg_novedades_nomina` | Payroll novelties with base values and periods. |
| `stg_salarios_nomina` | Payroll salary entries linked to non-working time. |
| `stg_items_v2` | Item master data (reference, description, flags). |
| `stg_centros_costos` | Cost center hierarchy and status. |

Each staging model produces a view with typed columns and retains the `run_id` to identify the ingestion batch.

### Marts

| Model | Description |
| --- | --- |
| `dim_terceros` | Current snapshot of third parties (customers, suppliers, employees). |
| `fact_cxc` | Accounts receivable fact table with balances per document and third party. |
| `fact_nomina_no_laborado` | Non-working time fact table per employee and payroll concept. |

## Running dbt locally

```bash
export DBT_PROFILES_DIR=$PWD/infra/dbt
export DBT_PG_HOST=localhost
export DBT_PG_USER=analytics
export DBT_PG_PASSWORD=analytics
export DBT_PG_DBNAME=analytics

cd infra/dbt/analytics
dbt deps
dbt run
dbt test
```

Airflow runs the same commands automatically after each ingestion (`dbt run` + `dbt test`).
