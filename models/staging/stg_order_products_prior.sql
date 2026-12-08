{{ config(materialized='view') }}

-- One row per order line in "prior" orders. Staging only: cast + dedupe.
-- reordered = 1 means the user had bought this product in an earlier order.
select
    cast(order_id as {{ dbt.type_bigint() }}) as order_id,
    cast(product_id as {{ dbt.type_bigint() }}) as product_id,
    cast(add_to_cart_order as {{ dbt.type_bigint() }}) as add_to_cart_order,
    cast(reordered as {{ dbt.type_bigint() }}) as reordered
from {{ source('instacart_raw', 'order_products__prior') }}
qualify row_number() over (
    partition by order_id, product_id, add_to_cart_order order by add_to_cart_order
) = 1