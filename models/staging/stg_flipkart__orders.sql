WITH source AS (
    SELECT * FROM {{ source('flipkart_raw', 'orders') }}
),

deduplicated AS (
    SELECT
        TRIM(order_id) AS order_id,
        TRIM(customer_id) AS customer_id,
        CAST(order_timestamp AS TIMESTAMP) AS order_timestamp,
        DATE(order_timestamp) AS order_date,
        UPPER(TRIM(order_status)) AS order_status,
        COALESCE(NULLIF(TRIM(payment_method), ''), 'Unknown') AS payment_method,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(order_id)
            ORDER BY order_timestamp DESC
        ) AS row_num
    FROM source
    WHERE order_id IS NOT NULL
)

SELECT
    order_id,
    customer_id,
    order_timestamp,
    order_date,
    order_status,
    payment_method
FROM deduplicated
WHERE row_num = 1
