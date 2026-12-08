{{ config(materialized='view') }}

-- One row per order line in "prior" orders. Staging only: cast + dedupe.
-- reordered = 1 means the user had bought this product in an earlier order.
select
    cast(order_id as int64) as order_id,
    cast(product_id as int64) as product_id,
    cast(add_to_cart_order as int64) as add_to_cart_order,
    cast(reordered as int64) as reordered
from {{ source('instacart_raw', 'order_products__prior') }}
qualify row_number() over (
    partition by order_id, product_id, add_to_cart_order order by add_to_cart_order
) = 1
