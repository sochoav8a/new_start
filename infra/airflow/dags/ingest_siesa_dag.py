from __future__ import annotations

import json
import sys
from pathlib import Path

import pendulum
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from raw_ingestion.ingest_siesa_paginated import run_ingestion  # noqa: E402
from pipelines.staging import load_manifest_tables  # noqa: E402
from dbt_helpers import run_dbt_command  # noqa: E402


COLLECTION_PATH = Path("/opt/airflow/ConsultasEstandarTecnotienda.postman_collection.json")
ENV_PATH = Path("/opt/airflow/.env")
OUTPUT_DIR = Path("/opt/airflow/storage/raw")
DEFAULT_TIMEOUT = 240
POSTGRES_CONN_ID = "analytics_staging"
DBT_ENV = {
    "DBT_PG_HOST": "postgres",
    "DBT_PG_PORT": "5432",
    "DBT_PG_USER": "analytics",
    "DBT_PG_PASSWORD": "analytics",
    "DBT_PG_DBNAME": "analytics",
}


def run_siesa(**context) -> None:
    result = run_ingestion(
        collection_path=COLLECTION_PATH,
        env_path=ENV_PATH,
        output_dir=OUTPUT_DIR,
        timeout=DEFAULT_TIMEOUT,
        force_prod=True,
    )
    context["ti"].xcom_push(key="manifest_path", value=result["manifest_path"])
    context["ti"].xcom_push(key="output_root", value=result["output_root"])


def load_staging(**context) -> None:
    ti = context["ti"]
    manifest_path = ti.xcom_pull(task_ids="run_siesa_ingestor", key="manifest_path")
    output_root = ti.xcom_pull(task_ids="run_siesa_ingestor", key="output_root")
    if not manifest_path or not output_root:
        raise ValueError("Missing manifest_path or output_root from previous task")

    manifest_path = Path(manifest_path)
    output_root = Path(output_root)
    run_id = output_root.name

    tables = load_manifest_tables(manifest_path)
    if not tables:
        ti.log.info("No tables to load for run %s", run_id)
        return

    hook = PostgresHook(postgres_conn_id=POSTGRES_CONN_ID)
    hook.run("CREATE SCHEMA IF NOT EXISTS stg")

    for table_slug, rows in tables.items():
        table_name = f"stg.raw_{table_slug}"
        hook.run(f"CREATE TABLE IF NOT EXISTS {table_name} (run_id text, payload jsonb)")
        hook.run(f"DELETE FROM {table_name} WHERE run_id = %s", parameters=(run_id,))

        if not rows:
            continue

        payload_rows = [(run_id, json.dumps(row)) for row in rows]
        hook.insert_rows(table_name, payload_rows, target_fields=["run_id", "payload"])
        ti.log.info("Loaded %s rows into %s", len(rows), table_name)


with DAG(
    dag_id="ingest_siesa",
    description="Ingest Siesa APIs and load raw data into Postgres staging",
    start_date=pendulum.datetime(2025, 10, 13, tz="UTC"),
    schedule="0 6,18 * * *",
    catchup=False,
    tags=["ingestion"],
) as dag:
    ingest_task = PythonOperator(
        task_id="run_siesa_ingestor",
        python_callable=run_siesa,
    )

    load_task = PythonOperator(
        task_id="load_staging",
        python_callable=load_staging,
    )

    dbt_run_task = PythonOperator(
        task_id="dbt_run",
        python_callable=lambda: run_dbt_command(["run"], env_overrides=DBT_ENV),
    )

    dbt_test_task = PythonOperator(
        task_id="dbt_test",
        python_callable=lambda: run_dbt_command(["test"], env_overrides=DBT_ENV),
    )

    ingest_task >> load_task >> dbt_run_task >> dbt_test_task
