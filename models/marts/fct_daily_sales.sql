select
    order_date,
    count(distinct order_id) as total_orders,
    count(distinct user_id) as total_customers,
    sum(items_purchased) as total_items,
    sum(revenue_usd) as total_revenue_usd,
    sum(cost_usd) as total_cost_usd,
    sum(gross_profit_usd) as total_gross_profit_usd
from {{ ref('int_orders_profit') }}
group by order_date