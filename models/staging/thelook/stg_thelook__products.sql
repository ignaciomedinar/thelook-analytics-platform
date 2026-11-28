with source as (
    select * from {{ source('thelook', 'products') }}
),

renamed as (
    select
        id as product_id,
        distribution_center_id,
        name as product_name,
        brand,
        category,
        department,
        sku,
        cast(cost as numeric) as cost,
        cast(retail_price as numeric) as retail_price
    from source
)

select * from renamed
