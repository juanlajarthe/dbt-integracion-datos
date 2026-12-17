select
    o.order_date,
    o.utm_source,
    i.product_id,
    i.product_name,
    count(*) as total_items,
    count(distinct i.order_id) as total_orders,
    sum(i.revenue_usd) as revenue_usd,
    sum(i.cost_usd) as cost_usd,
    sum(i.gross_profit_usd) as gross_profit_usd
from {{ ref('stg_order_items') }} i
inner join {{ ref('obt_orders_enriched') }} o
    on i.order_id = o.order_id
group by 1, 2, 3, 4
