{{ config(materialized='table') }}

-- THE metrics layer: each metric defined once, here. Dashboards read this mart.
-- This dataset has no calendar dates, so the time axis is the user's order
-- sequence (order_number 1, 2, 3, ...). See docs/metrics.md for definitions.
select
    order_number,
    count(*) as orders,
    count(distinct user_id) as users,
    avg(basket_size) as avg_basket_size,
    sum(reorder_items) / sum(basket_size) as reorder_rate,
    avg(days_since_prior_order) as avg_days_since_prior_order,
    avg(distinct_departments) as avg_distinct_departments
from {{ ref('fct_orders') }}
group by 1
