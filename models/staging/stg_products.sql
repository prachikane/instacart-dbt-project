{{ config(materialized='view') }}

-- One row per product. Staging only: cast + dedupe.
select
    cast(product_id as int64) as product_id,
    product_name,
    cast(aisle_id as int64) as aisle_id,
    cast(department_id as int64) as department_id
from {{ source('instacart_raw', 'products') }}
qualify row_number() over (partition by product_id order by product_id) = 1
