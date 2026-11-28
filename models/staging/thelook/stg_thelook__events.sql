-- IP address is left out because it is personal data.
with source as (
    select * from {{ source('thelook', 'events') }}
),

renamed as (
    select
        id as event_id,
        user_id,
        session_id,
        sequence_number,
        lower(event_type) as event_type,
        uri,
        lower(browser) as browser,
        lower(traffic_source) as traffic_source,
        city,
        state,
        postal_code,
        created_at
    from source
)

select * from renamed
