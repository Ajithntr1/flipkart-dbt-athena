SELECT
    order_id,
    gross_order_revenue,
    net_order_revenue
FROM {{ ref('fct_orders') }}
WHERE net_order_revenue < 0
   OR net_order_revenue > gross_order_revenue
