WITH items AS (
    SELECT * FROM {{ ref('int_order_items_enriched') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_flipkart__orders') }}
),

shipments AS (
    SELECT * FROM {{ ref('stg_flipkart__shipments') }}
)

SELECT
    i.seller_id,
    COALESCE(s.logistics_partner, 'Unassigned') AS logistics_partner,
    COUNT(DISTINCT i.order_id) AS total_orders,
    SUM(i.quantity) AS total_units_sold,
    CAST(SUM(i.net_item_revenue) AS DECIMAL(14, 2)) AS total_net_revenue,
    COUNT(DISTINCT CASE WHEN o.order_status = 'RETURNED' THEN i.order_id END) AS returned_orders,
    CAST(
        COUNT(DISTINCT CASE WHEN o.order_status = 'RETURNED' THEN i.order_id END) * 100.0
        / NULLIF(COUNT(DISTINCT i.order_id), 0)
        AS DECIMAL(6, 2)
    ) AS return_rate_pct,
    COUNT(DISTINCT CASE WHEN s.is_sla_breached = FALSE THEN s.shipment_id END) AS on_time_shipments,
    CAST(
        COUNT(DISTINCT CASE WHEN s.is_sla_breached = FALSE THEN s.shipment_id END) * 100.0
        / NULLIF(COUNT(DISTINCT s.shipment_id), 0)
        AS DECIMAL(6, 2)
    ) AS on_time_sla_pct
FROM items i
INNER JOIN orders o
    ON i.order_id = o.order_id
LEFT JOIN shipments s
    ON i.order_id = s.order_id
GROUP BY 1, 2
