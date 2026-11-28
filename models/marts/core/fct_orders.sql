-- Grain: one row per order.
select *
from {{ ref('int_orders__aggregated') }}
where {{ is_not_future('created_at') }}
