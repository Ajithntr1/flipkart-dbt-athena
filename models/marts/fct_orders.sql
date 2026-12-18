{{
    config(
        materialized='incremental',
        unique_key='order_id',
        incremental_strategy='merge',
        table_type='iceberg'
    )
}}

WITH orders AS (
    SELECT * FROM {{ ref('stg_flipkart__orders') }}
    {% if is_incremental() %}
        WHERE order_timestamp >= (SELECT MAX(order_timestamp) FROM {{ this }})
    {% endif %}
),

order_items_agg AS (
    -- Pre-aggregate to order_id grain to prevent fan-out when joining shipments
    SELECT
        order_id,
        COUNT(DISTINCT order_item_id) AS line_item_count,
        SUM(quantity) AS total_units,
        CAST(SUM(gross_item_revenue) AS DECIMAL(14, 2)) AS gross_order_revenue,
        CAST(SUM(gross_item_revenue + discount_amount) AS DECIMAL(14, 2)) AS net_order_revenue
    FROM {{ ref('int_order_items_enriched') }}
    GROUP BY 1
),

shipments AS (
    SELECT * FROM {{ ref('stg_flipkart__shipments') }}
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_timestamp,
    o.order_date,
    o.order_status,
    o.payment_method,
    COALESCE(oi.line_item_count, 0) AS line_item_count,
    COALESCE(oi.total_units, 0) AS total_units,
    CAST(COALESCE(oi.gross_order_revenue, 0) AS DECIMAL(14, 2)) AS gross_order_revenue,
    CAST(COALESCE(oi.net_order_revenue, 0) AS DECIMAL(14, 2)) AS net_order_revenue,
    s.shipment_id,
    COALESCE(s.logistics_partner, 'Not Shipped') AS logistics_partner,
    s.promised_delivery_days,
    s.actual_delivery_days,
    s.delivery_variance_days,
    COALESCE(s.is_sla_breached, FALSE) AS is_sla_breached
FROM orders o
LEFT JOIN order_items_agg oi
    ON o.order_id = oi.order_id
LEFT JOIN shipments s
    ON o.order_id = s.order_id
