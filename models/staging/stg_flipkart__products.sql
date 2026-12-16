WITH source AS (
    SELECT * FROM {{ source('flipkart_raw', 'products') }}
),

cleaned AS (
    SELECT
        TRIM(product_id) AS product_id,
        TRIM(product_name) AS product_name,
        -- Strip brackets/quotes from '["Electronics >> Mobiles & Accessories >> Smartphones"]'
        SPLIT_PART(
            REPLACE(REPLACE(product_category_tree, '["', ''), '"]', ''),
            ' >> ',
            1
        ) AS main_category,
        SPLIT_PART(
            REPLACE(REPLACE(product_category_tree, '["', ''), '"]', ''),
            ' >> ',
            2
        ) AS sub_category,
        SPLIT_PART(
            REPLACE(REPLACE(product_category_tree, '["', ''), '"]', ''),
            ' >> ',
            3
        ) AS leaf_category,
        COALESCE(NULLIF(TRIM(brand), ''), 'Unbranded') AS brand,
        {{ clean_inr_currency('retail_price_raw') }} AS retail_price,
        {{ clean_inr_currency('discounted_price_raw') }} AS discounted_price
    FROM source
    WHERE product_id IS NOT NULL
)

SELECT * FROM cleaned
