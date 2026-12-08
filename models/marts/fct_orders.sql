{{ config(materialized='table') }}

-- One row per order (prior + train only — test orders have no line items).
-- Basket size = items in the order; it is the AOV proxy for this dataset
-- because there are no prices (see docs/metrics.md).
select
    order_id,
    user_id,
    eval_set,
    order_number,
    order_dow,
    order_hour_of_day,
    days_since_prior_order,
    count(*) as basket_size,
    sum(reordered) as reorder_items,
    sum(reordered) / count(*) as reorder_share,
    count(distinct department_id) as distinct_departments,
    count(distinct aisle_id) as distinct_aisles
from {{ ref('fct_order_items') }}
group by 1, 2, 3, 4, 5, 6, 7
