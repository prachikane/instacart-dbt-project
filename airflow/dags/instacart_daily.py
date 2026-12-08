"""Daily Instacart pipeline — skeleton.

Order: load raw CSVs to BigQuery (instacart_raw) -> dbt run -> dbt test.
Fill in the BigQuery load task with your own connection; the DAG structure
is the part that matters for the interview story: raw is never queried
directly, every transformation is a tested dbt model.
"""
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    "owner": "prachi",
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="instacart_daily",
    default_args=default_args,
    start_date=datetime(2026, 12, 1),
    schedule_interval="@daily",
    catchup=False,
    tags=["instacart", "dbt", "bigquery"],
) as dag:

    load_raw = BashOperator(
        task_id="load_raw",
        bash_command="cd /path/to/instacart-project && PROJECT=your-gcp-project ./load_to_bigquery.sh",
    )
    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command="cd /path/to/instacart-project && dbt run",
    )
    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command="cd /path/to/instacart-project && dbt test",
    )

    load_raw >> dbt_run >> dbt_test
