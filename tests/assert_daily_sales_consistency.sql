select *
from {{ ref('fct_daily_sales') }}
where
    total_gross_profit_usd is null
    or total_revenue_usd is null
    or total_cost_usd is null
    or total_gross_profit_usd <> total_revenue_usd - total_cost_usd
    or total_customers > total_orders
    or total_items < total_orders