-- Grain: one row per order item. Revenue metrics are built on this table.
select *
from {{ ref('int_order_items__enriched') }}
where {{ is_not_future('created_at') }}
