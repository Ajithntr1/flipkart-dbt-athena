WITH customers AS (
    SELECT * FROM {{ ref('stg_flipkart__customers') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_flipkart__orders') }}
),

order_items AS (
    SELECT * FROM {{ ref('int_order_items_enriched') }}
),

order_totals AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(DISTINCT CASE WHEN o.order_status = 'DELIVERED' THEN o.order_id END) AS delivered_orders,
        COUNT(DISTINCT CASE WHEN o.order_status IN ('CANCELLED', 'RETURNED') THEN o.order_id END) AS cancelled_or_returned_orders,
        COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.net_item_revenue ELSE 0 END), 0) AS lifetime_net_spend,
        MIN(o.order_date) AS first_order_date,
        MAX(o.order_date) AS last_order_date
    FROM orders o
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY 1
)

SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.loyalty_tier,
    c.signup_date,
    COALESCE(ot.total_orders, 0) AS total_orders,
    COALESCE(ot.delivered_orders, 0) AS delivered_orders,
    COALESCE(ot.cancelled_or_returned_orders, 0) AS cancelled_or_returned_orders,
    CAST(COALESCE(ot.lifetime_net_spend, 0) AS DECIMAL(14, 2)) AS lifetime_net_spend,
    ot.first_order_date,
    ot.last_order_date,
    CASE
        WHEN COALESCE(ot.lifetime_net_spend, 0) >= 100000 THEN 'VIP'
        WHEN COALESCE(ot.lifetime_net_spend, 0) >= 25000 THEN 'High Value'
        WHEN COALESCE(ot.total_orders, 0) >= 1 THEN 'Active'
        ELSE 'Prospect'
    END AS customer_value_segment
FROM customers c
LEFT JOIN order_totals ot
    ON c.customer_id = ot.customer_id
