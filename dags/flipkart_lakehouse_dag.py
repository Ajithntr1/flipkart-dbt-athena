from datetime import datetime, timedelta
import boto3
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator

PROJECT_DIR = "/workspaces/flipkart-dbt-athena"
BUCKET = "flipkart-lakehouse-469294532173-ap-southeast-2"
REQUIRED_KEYS = [
    "raw/orders/orders.parquet",
    "raw/order_items/order_items.parquet",
    "raw/customers/customers.parquet",
    "raw/products/products.parquet",
    "raw/shipments/shipments.parquet",
]

def check_s3_raw_files(**context):
    s3 = boto3.client("s3", region_name="ap-southeast-2")
    for key in REQUIRED_KEYS:
        resp = s3.head_object(Bucket=BUCKET, Key=key)
        size_kb = round(resp["ContentLength"] / 1024, 2)
        if size_kb <= 0:
            raise ValueError(f"Empty raw file detected in S3: {key}")
        print(f"[OK] Verified {key} ({size_kb} KB)")

default_args = {
    "owner": "ajith_data_eng",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=2),
}

with DAG(
    dag_id="flipkart_daily_lakehouse",
    description="Orchestrates S3 raw checks, SCD Type 2 snapshots, and dbt Athena Iceberg marts",
    default_args=default_args,
    start_date=datetime(2026, 12, 1),
    schedule="0 2 * * *",
    catchup=False,
    tags=["flipkart", "dbt", "athena", "iceberg"],
) as dag:

    t1_check_s3 = PythonOperator(
        task_id="verify_s3_raw_files",
        python_callable=check_s3_raw_files,
    )

    t2_dbt_snapshot = BashOperator(
        task_id="run_dbt_scd2_snapshot",
        bash_command=f"cd {PROJECT_DIR} && dbt snapshot",
    )

    t3_dbt_build = BashOperator(
        task_id="run_dbt_build_and_tests",
        bash_command=f"cd {PROJECT_DIR} && dbt build",
    )

    t1_check_s3 >> t2_dbt_snapshot >> t3_dbt_build
