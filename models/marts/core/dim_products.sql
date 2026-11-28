-- Grain: one row per product.
with products as (
    select * from {{ ref('stg_thelook__products') }}
),

distribution_centers as (
    select * from {{ ref('stg_thelook__distribution_centers') }}
)

select
    products.product_id,
    products.product_name,
    products.brand,
    products.category,
    products.department,
    products.sku,
    products.cost,
    products.retail_price,
    products.retail_price - products.cost as list_margin,
    products.distribution_center_id,
    distribution_centers.distribution_center_name
from products
left join distribution_centers
    on products.distribution_center_id = distribution_centers.distribution_center_id
