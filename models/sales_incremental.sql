{{ config(
    materialized='incremental',
    unique_key='sale_id',
    
) }}

with source_data as (

    -- example: add a new column for discount
SELECT
    sale_id,
    customer_id,
    product_id,
    sale_date,
    amount,
    amount * 0.1 AS discount,   -- new feature
    updated_at
FROM {{ source('raw', 'sales_raw') }}


)

select *
from source_data

{% if is_incremental() %}
    -- Only load new or updated rows
    where updated_at > (select max(updated_at) from {{ this }})
{% endif %}
