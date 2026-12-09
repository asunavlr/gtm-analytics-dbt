"""Airflow DAG: refresh raw data, build dbt models and run data quality tests daily."""
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

PROJECT = "/opt/airflow/gtm-analytics-dbt"
DBT = f"cd {PROJECT} && DBT_PROFILES_DIR=. dbt"

with DAG(
    dag_id="gtm_analytics",
    start_date=datetime(2026, 12, 1),
    schedule="0 6 * * *",
    catchup=False,
    default_args={"retries": 2, "retry_delay": timedelta(minutes=5)},
    tags=["dbt", "gtm", "data-quality"],
) as dag:
    extract = BashOperator(task_id="extract", bash_command=f"cd {PROJECT} && python scripts/generate_data.py")
    seed = BashOperator(task_id="dbt_seed", bash_command=f"{DBT} seed")
    staging = BashOperator(task_id="dbt_staging", bash_command=f"{DBT} build --select staging")
    marts = BashOperator(task_id="dbt_marts", bash_command=f"{DBT} build --select marts")
    quality = BashOperator(task_id="dbt_quality_tests", bash_command=f"{DBT} test --select test_type:singular")
    extract >> seed >> staging >> marts >> quality
