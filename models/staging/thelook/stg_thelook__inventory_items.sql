-- The source repeats product attributes on every unit.
-- Only the keys are kept here. Product details come from stg_thelook__products.
with source as (
    select * from {{ source('thelook', 'inventory_items') }}
),

renamed as (
    select
        id as inventory_item_id,
        product_id,
        product_distribution_center_id as distribution_center_id,
        cast(cost as numeric) as cost,
        created_at,
        sold_at
    from source
)

select * from renamed
