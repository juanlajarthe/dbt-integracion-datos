with orders_by_session as (

    select
        website_session_id,
        count(*) as orders,
        sum(revenue_usd) as revenue,
        sum(gross_profit_usd) as margin
    from {{ ref('int_orders_profit') }}
    group by website_session_id

)

select
    s.session_date,
    s.session_month,
    s.utm_source,
    s.utm_campaign,
    s.device_type,
    count(*) as sessions,
    count(*) filter (where o.orders > 0) as converted_sessions,
    coalesce(sum(o.orders), 0) as orders,
    round(
        100.0 * count(*) filter (where o.orders > 0)
        / nullif(count(*), 0), 2
    ) as conversion_rate,
    coalesce(sum(o.revenue), 0) as revenue_usd,
    coalesce(sum(o.margin), 0) as gross_profit_usd
from {{ ref('stg_sessions') }} s
left join orders_by_session o
    on s.website_session_id = o.website_session_id
group by 1, 2, 3, 4, 5