-- Rolls order items up to one row per order.
with order_items as (
    select * from {{ ref('int_order_items__enriched') }}
),

orders as (
    select * from {{ ref('stg_thelook__orders') }}
),

item_totals as (
    select
        order_id,
        count(*) as item_count,
        countif(is_returned) as returned_item_count,
        sum(gross_revenue) as gross_revenue,
        sum(net_revenue) as net_revenue,
        sum(gross_margin) as gross_margin
    from order_items
    group by 1
)

select
    orders.order_id,
    orders.user_id,
    orders.order_status,
    orders.created_at,
    orders.shipped_at,
    orders.delivered_at,
    orders.returned_at,
    item_totals.item_count,
    item_totals.returned_item_count,
    item_totals.gross_revenue,
    item_totals.net_revenue,
    item_totals.gross_margin
from orders
inner join item_totals
    on orders.order_id = item_totals.order_id
