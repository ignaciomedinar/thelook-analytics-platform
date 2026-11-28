{#-
    Grain: one row per web session.

    Incremental because events is the largest source and only grows.
    Each run reprocesses sessions touched in the last 3 days, because a
    session that started before the cutoff can still receive new events.
    The merge on session_id replaces those rows instead of duplicating them.
-#}
{{
    config(
        materialized='incremental',
        unique_key='session_id',
        incremental_strategy='merge',
        partition_by={'field': 'session_date', 'data_type': 'date'},
        cluster_by=['traffic_source'],
        on_schema_change='append_new_columns'
    )
}}

{% set lookback_days = 3 %}

with events as (
    select *
    from {{ ref('stg_thelook__events') }}
    where {{ is_not_future('created_at') }}

    {% if is_incremental() %}
        and session_id in (
            select distinct session_id
            from {{ ref('stg_thelook__events') }}
            where created_at >= timestamp_sub(
                (select max(session_ended_at) from {{ this }}),
                interval {{ lookback_days }} day
            )
        )
    {% endif %}
),

sessions as (
    select
        session_id,
        max(user_id) as user_id,
        min(created_at) as session_started_at,
        max(created_at) as session_ended_at,
        count(*) as event_count,
        array_agg(traffic_source order by sequence_number limit 1)[offset(0)] as traffic_source,
        array_agg(browser order by sequence_number limit 1)[offset(0)] as browser,
        array_agg(uri order by sequence_number limit 1)[offset(0)] as landing_page,
        countif(event_type = 'product') > 0 as viewed_product,
        countif(event_type = 'cart') > 0 as added_to_cart,
        countif(event_type = 'purchase') > 0 as purchased
    from events
    group by 1
)

select
    *,
    date(session_started_at) as session_date,
    timestamp_diff(session_ended_at, session_started_at, second) as duration_seconds
from sessions
