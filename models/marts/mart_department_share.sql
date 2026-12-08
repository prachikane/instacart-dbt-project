{{ config(materialized='table') }}

-- Department mix: each department's share of all order lines and orders.
-- Part of the metrics layer — defined once, here. See docs/metrics.md.
select
    d.department_id,
    d.department,
    count(*) as items,
    count(*) / sum(count(*)) over () as item_share,
    count(distinct f.order_id) as orders_with_department,
    avg(f.reordered) as reorder_rate
from {{ ref('fct_order_items') }} as f
left join {{ ref('dim_products') }} as d on f.product_id = d.product_id
group by 1, 2
