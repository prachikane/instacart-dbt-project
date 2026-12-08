-- Reconciliation test: the fact table must account for every staged line,
-- and the order-grain rollup must sum back to the line-grain fact.
-- Returns rows only when something disagrees (dbt fails the test then).
with staged as (
    select count(*) as n
    from (
        select * from {{ ref('stg_order_products_prior') }}
        union all
        select * from {{ ref('stg_order_products_train') }}
    )
),

fact as (
    select count(*) as n from {{ ref('fct_order_items') }}
),

rollup as (
    select sum(basket_size) as n from {{ ref('fct_orders') }}
)

select
    staged.n as staged_lines,
    fact.n as fact_lines,
    rollup.n as rollup_items
from staged, fact, rollup
where staged.n != fact.n
   or fact.n != rollup.n
