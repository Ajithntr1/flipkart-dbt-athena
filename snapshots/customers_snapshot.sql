{% snapshot customers_snapshot %}

{{
    config(
      target_schema='flipkart_analytics_snapshots',
      unique_key='customer_id',
      strategy='check',
      check_cols=['city', 'loyalty_tier'],
      table_type='iceberg',
      format='parquet',
      invalidate_hard_deletes=True
    )
}}

SELECT
    customer_id,
    customer_name,
    city,
    loyalty_tier,
    signup_timestamp,
    signup_date
FROM {{ ref('stg_flipkart__customers') }}

{% endsnapshot %}
