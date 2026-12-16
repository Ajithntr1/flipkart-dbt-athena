WITH products AS (
    SELECT * FROM {{ ref('stg_flipkart__products') }}
),

item_sales AS (
    SELECT
        product_id,
        SUM(quantity) AS total_units_sold,
        SUM(net_item_revenue) AS total_net_revenue
    FROM {{ ref('int_order_items_enriched') }}
    GROUP BY 1
)

SELECT
    p.product_id,
    p.product_name,
    p.main_category,
    p.sub_category,
    p.leaf_category,
    p.brand,
    p.retail_price,
    p.discounted_price,
    CASE
        WHEN p.retail_price > 0
            THEN CAST(((p.retail_price - p.discounted_price) / p.retail_price) * 100 AS DECIMAL(6, 2))
        ELSE 0
    END AS catalog_discount_pct,
    COALESCE(s.total_units_sold, 0) AS total_units_sold,
    CAST(COALESCE(s.total_net_revenue, 0) AS DECIMAL(14, 2)) AS total_net_revenue
FROM products p
LEFT JOIN item_sales s
    ON p.product_id = s.product_id
