WITH items AS (
    SELECT * FROM {{ ref('stg_flipkart__order_items') }}
),

products AS (
    SELECT * FROM {{ ref('stg_flipkart__products') }}
)

SELECT
    i.order_item_id,
    i.order_id,
    i.product_id,
    i.seller_id,
    p.main_category,
    p.sub_category,
    p.brand,
    i.quantity,
    p.retail_price AS unit_retail_price,
    p.discounted_price AS unit_base_price,
    i.item_discount_pct,
    CAST(i.quantity * p.discounted_price AS DECIMAL(14, 2)) AS gross_item_revenue,
    CAST(
        i.quantity * p.discounted_price * (1 - (i.item_discount_pct / 100.0))
        AS DECIMAL(14, 2)
    ) AS net_item_revenue
FROM items i
LEFT JOIN products p
    ON i.product_id = p.product_id
