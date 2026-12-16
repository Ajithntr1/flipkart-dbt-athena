WITH source AS (
    SELECT * FROM {{ source('flipkart_raw', 'customers') }}
),

cleaned AS (
    SELECT
        TRIM(customer_id) AS customer_id,
        TRIM(customer_name) AS customer_name,
        -- Standardize mixed-case & trailing spaces: 'bengaluru ' / 'MUMBAI' -> 'Bengaluru' / 'Mumbai'
        CONCAT(
            UPPER(SUBSTR(TRIM(city), 1, 1)),
            LOWER(SUBSTR(TRIM(city), 2))
        ) AS city,
        -- Explicit NULL handling for categorical tier
        COALESCE(NULLIF(TRIM(loyalty_tier), ''), 'Standard') AS loyalty_tier,
        CAST(signup_date AS TIMESTAMP) AS signup_timestamp,
        DATE(signup_date) AS signup_date
    FROM source
    WHERE customer_id IS NOT NULL
)

SELECT * FROM cleaned
