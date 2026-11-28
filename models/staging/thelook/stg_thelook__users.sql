-- Names, email and street address are left out on purpose.
-- Downstream models never need them, so they never leave the source.
with source as (
    select * from {{ source('thelook', 'users') }}
),

renamed as (
    select
        id as user_id,
        age,
        lower(gender) as gender,
        city,
        state,
        postal_code,
        country,
        latitude,
        longitude,
        lower(traffic_source) as traffic_source,
        created_at
    from source
)

select * from renamed
