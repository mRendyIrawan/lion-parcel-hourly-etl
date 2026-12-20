from datetime import datetime, timedelta

from airflow.sdk import DAG, task
from etl.retail_transactions import load_retail_transactions


with DAG(
    dag_id="retail_transactions_hourly",
    description="Synchronise Lion Parcel retail transactions into the DWH",
    start_date=datetime(2026, 12, 18),
    schedule="0 * * * *",
    catchup=False,
    default_args={
        "owner": "data_engineering",
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
    },
    tags=["lion_parcel", "etl"],
) as dag:

    @task
    def sync_retail_transactions():
        load_retail_transactions()

    sync_retail_transactions()