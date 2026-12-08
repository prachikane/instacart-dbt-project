{{ config(materialized='table') }}

-- One row per order line (order_id + product_id), prior + train orders unioned,
-- enriched with order context (user, sequence, timing) and product hierarchy.
-- "test" orders have no line items in the released data, so they don't appear.
-- There is no price column in this dataset — basket size, not dollars, is the
-- volume measure (see docs/metrics.md).
with lines as (
    select * from {{ ref('stg_order_products_prior') }}
    union all
    select * from {{ ref('stg_order_products_train') }}
)

select
    l.order_id,
    l.product_id,
    l.add_to_cart_order,
    l.reordered,
    o.user_id,
    o.eval_set,
    o.order_number,
    o.order_dow,
    o.order_hour_of_day,
    o.days_since_prior_order,
    p.aisle_id,
    p.department_id
from lines as l
join {{ ref('stg_orders') }} as o on l.order_id = o.order_id
left join {{ ref('stg_products') }} as p on l.product_id = p.product_id
