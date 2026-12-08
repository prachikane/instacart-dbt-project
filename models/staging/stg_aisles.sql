{{ config(materialized='view') }}

-- One row per aisle (lookup). Staging only: cast + dedupe.
select
    cast(aisle_id as {{ dbt.type_bigint() }}) as aisle_id,
    aisle
from {{ source('instacart_raw', 'aisles') }}
qualify row_number() over (partition by aisle_id order by aisle_id) = 1