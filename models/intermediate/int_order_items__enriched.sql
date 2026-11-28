-- One row per order item, with unit cost and revenue flags added.
-- This is the single place where "what counts as revenue" is decided.
with order_items as (
    select * from {{ ref('stg_thelook__order_items') }}
),

inventory_items as (
    select inventory_item_id, cost, distribution_center_id
    from {{ ref('stg_thelook__inventory_items') }}
),

enriched as (
    select
        order_items.order_item_id,
        order_items.order_id,
        order_items.user_id,
        order_items.product_id,
        order_items.inventory_item_id,
        inventory_items.distribution_center_id,
        order_items.order_item_status,
        order_items.created_at,
        order_items.shipped_at,
        order_items.delivered_at,
        order_items.returned_at,

        order_items.sale_price as gross_revenue,
        inventory_items.cost,

        order_items.order_item_status = 'cancelled' as is_cancelled,
        order_items.order_item_status = 'returned' as is_returned,

        -- Net revenue excludes cancelled and returned items.
        case
            when order_items.order_item_status in ('cancelled', 'returned') then 0
            else order_items.sale_price
        end as net_revenue,

        case
            when order_items.order_item_status in ('cancelled', 'returned') then 0
            else order_items.sale_price - inventory_items.cost
        end as gross_margin
    from order_items
    left join inventory_items
        on order_items.inventory_item_id = inventory_items.inventory_item_id
)

select * from enriched
