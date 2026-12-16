WITH source AS (
    SELECT * FROM {{ source('flipkart_raw', 'order_items') }}
),

cleaned AS (
    SELECT
        TRIM(order_item_id) AS order_item_id,
        TRIM(order_id) AS order_id,
        TRIM(product_id) AS product_id,
        TRIM(seller_id) AS seller_id,
        CAST(quantity AS INTEGER) AS quantity,
        CAST(COALESCE(item_discount_pct, 0) AS DECIMAL(5, 2)) AS item_discount_pct
    FROM source
    WHERE order_item_id IS NOT NULL
)

SELECT * FROM cleaned
