select
    order_id,
    user_id,
    primary_product_id,
    website_session_id,
    cast(order_created_at as date) as order_date,
    items_purchased,
    revenue_usd,
    cost_usd,
    revenue_usd - cost_usd as gross_profit_usd
from {{ ref('stg_orders') }}