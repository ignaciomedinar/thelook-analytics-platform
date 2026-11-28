-- Grain: one row per customer, with lifetime order history.
with users as (
    select * from {{ ref('stg_thelook__users') }}
),

orders as (
    select * from {{ ref('fct_orders') }}
),

order_history as (
    select
        user_id,
        min(created_at) as first_order_at,
        max(created_at) as last_order_at,
        count(*) as lifetime_orders,
        sum(net_revenue) as lifetime_net_revenue
    from orders
    group by 1
)

select
    users.user_id,
    users.age,
    users.gender,
    users.city,
    users.state,
    users.country,
    users.traffic_source as acquisition_channel,
    users.created_at as signed_up_at,
    order_history.first_order_at,
    order_history.last_order_at,
    coalesce(order_history.lifetime_orders, 0) as lifetime_orders,
    coalesce(order_history.lifetime_net_revenue, 0) as lifetime_net_revenue,
    order_history.user_id is not null as has_ordered
from users
left join order_history
    on users.user_id = order_history.user_id
where {{ is_not_future('users.created_at') }}
