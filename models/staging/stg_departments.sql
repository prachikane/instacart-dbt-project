{{ config(materialized='view') }}

-- One row per department (lookup). Staging only: cast + dedupe.
select
    cast(department_id as int64) as department_id,
    department
from {{ source('instacart_raw', 'departments') }}
qualify row_number() over (partition by department_id order by department_id) = 1
