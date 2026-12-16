{% macro clean_inr_currency(column_name) %}
    CAST(
        NULLIF(
            REPLACE(REPLACE(TRIM({{ column_name }}), '₹', ''), ',', ''),
            ''
        ) AS DECIMAL(12, 2)
    )
{% endmacro %}
