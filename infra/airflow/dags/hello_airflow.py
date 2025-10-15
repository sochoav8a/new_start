from __future__ import annotations

import logging
from datetime import datetime

import pendulum
from airflow import DAG
from airflow.operators.empty import EmptyOperator
from airflow.operators.python import PythonOperator


def _log_environment(**context):
    logging.info("Hello from Airflow! Dag run id=%s", context["run_id"])
    logging.info("Execution date: %s", context["execution_date"])
    logging.info("Next run scheduled: %s", context.get("next_execution_date"))


with DAG(
    dag_id="hello_airflow",
    description="Quick sanity DAG to verify scheduler/webserver",
    start_date=pendulum.datetime(2025, 10, 13, tz="UTC"),
    schedule="@daily",
    catchup=False,
    default_args={"owner": "data-platform", "depends_on_past": False},
    tags=["sanity"],
) as dag:
    start = EmptyOperator(task_id="start")

    log_env = PythonOperator(
        task_id="log_environment",
        python_callable=_log_environment,
    )

    finish = EmptyOperator(task_id="finish")

    start >> log_env >> finish
