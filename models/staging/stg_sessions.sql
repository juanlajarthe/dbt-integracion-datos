select
    website_session_id,
    created_at as session_created_at,
    user_id,
    is_repeat_session = 1 as is_repeat_session,
    coalesce(utm_source, 'direct') as utm_source,
    coalesce(utm_campaign, 'none') as utm_campaign,
    lower(trim(device_type)) as device_type,
    cast(created_at as date) as session_date,
    cast(date_trunc('month', created_at) as date) as session_month
from {{ source('mysql', 'website_sessions') }}