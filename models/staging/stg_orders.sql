{{ config(materialized='view') }}

-- One row per order. Staging only: rename, cast, dedupe. No business logic.
-- Note: this dataset has NO calendar dates. order_dow is day of week (0-6),
-- order_hour_of_day is 0-23, and days_since_prior_order is capped at 30
-- in the source data (null for each user's first order).
select
    cast(order_id as {{ dbt.type_bigint() }}) as order_id,
    cast(user_id as {{ dbt.type_bigint() }}) as user_id,
    eval_set,
    cast(order_number as {{ dbt.type_bigint() }}) as order_number,
    cast(order_dow as {{ dbt.type_bigint() }}) as order_dow,
    cast(order_hour_of_day as {{ dbt.type_bigint() }}) as order_hour_of_day,
    cast(days_since_prior_order as {{ dbt.type_float() }}) as days_since_prior_order
from {{ source('instacart_raw', 'orders') }}
qualify row_number() over (partition by order_id order by order_number) = 1