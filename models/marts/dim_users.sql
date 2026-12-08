{{ config(materialized='table') }}

-- One row per user, derived (the raw data has no user table).
-- cumulative_days_active sums days_since_prior_order across the user's orders.
-- That column is capped at 30 in the source data, so the sum is a LOWER BOUND
-- on true elapsed days — treat reached_180d as "at least 180 days of observed
-- activity", not an exact calendar measure. See docs/metrics.md.
with user_orders as (
    select
        user_id,
        count(*) as total_orders,
        max(order_number) as max_order_number,
        avg(days_since_prior_order) as avg_days_between_orders,
        sum(coalesce(days_since_prior_order, 0)) as cumulative_days_active
    from {{ ref('stg_orders') }}
    group by 1
),

user_baskets as (
    select
        user_id,
        avg(basket_size) as avg_basket_size,
        sum(reorder_items) / sum(basket_size) as overall_reorder_rate
    from {{ ref('fct_orders') }}
    group by 1
)

select
    u.user_id,
    u.total_orders,
    u.max_order_number,
    u.avg_days_between_orders,
    u.cumulative_days_active,
    u.cumulative_days_active >= 180 as reached_180d,
    u.max_order_number >= 10 as reached_10_orders,
    b.avg_basket_size,
    b.overall_reorder_rate
from user_orders as u
left join user_baskets as b on u.user_id = b.user_id
