select
    o.*,
    cast(date_trunc('month', o.order_date) as date) as order_month,
    s.utm_source,
    s.utm_campaign,
    s.device_type,
    s.is_repeat_session,
    p.product_name as primary_product_name,
    case
        when o.revenue_usd >= 100 then 'High Value'
        when o.revenue_usd >= 50 then 'Medium Value'
        when o.revenue_usd is not null then 'Low Value'
        else 'Unknown'
    end as order_tier
from {{ ref('int_orders_profit') }} o
left join {{ ref('stg_sessions') }} s
    on o.website_session_id = s.website_session_id
left join {{ source('mysql', 'products') }} p
    on o.primary_product_id = p.product_id