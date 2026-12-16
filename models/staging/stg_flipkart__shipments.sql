WITH source AS (
    SELECT * FROM {{ source('flipkart_raw', 'shipments') }}
),

cleaned AS (
    SELECT
        TRIM(shipment_id) AS shipment_id,
        TRIM(order_id) AS order_id,
        TRIM(logistics_partner) AS logistics_partner,
        CAST(promised_delivery_days AS INTEGER) AS promised_delivery_days,
        CAST(actual_delivery_days AS INTEGER) AS actual_delivery_days,
        (CAST(actual_delivery_days AS INTEGER) - CAST(promised_delivery_days AS INTEGER)) AS delivery_variance_days,
        CASE
            WHEN CAST(actual_delivery_days AS INTEGER) > CAST(promised_delivery_days AS INTEGER) THEN TRUE
            ELSE FALSE
        END AS is_sla_breached
    FROM source
    WHERE shipment_id IS NOT NULL
)

SELECT * FROM cleaned
