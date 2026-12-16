# Flipkart E-Commerce Lakehouse (dbt + AWS Athena + Apache Iceberg)

End-to-end Analytics Engineering pipeline ingesting raw multi-table e-commerce datasets into Amazon S3 (`ap-southeast-2`), cataloging schemas via AWS Glue Crawler, and transforming raw Parquet tables into a tested Star Schema on Apache Iceberg using `dbt-athena`.

## Architecture
- **Raw Layer:** Amazon S3 Parquet (`s3://flipkart-lakehouse-469294532173-ap-southeast-2/raw/`) -> AWS Glue Data Catalog (`flipkart_raw_db`)
- **Staging Layer (Views):** `stg_flipkart__customers`, `stg_flipkart__products`, `stg_flipkart__orders` (deduplicated via `ROW_NUMBER()`), `stg_flipkart__order_items`, `stg_flipkart__shipments`
- **Intermediate Layer (Ephemeral CTE):** `int_order_items_enriched`
- **Marts Layer (Apache Iceberg Tables):** `dim_customers`, `dim_products`, `fct_orders` (incremental merge at `order_id` grain), `mart_seller_sla_performance`
- **Testing & CI/CD:** 38 automated dbt schema & custom SQL tests executed on every push/PR via GitHub Actions.
