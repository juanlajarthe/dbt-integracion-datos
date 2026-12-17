select
    i.order_item_id,
    i.order_id,
    i.product_id,
    p.product_name,
    i.is_primary_item = 1 as is_primary_item,
    cast(i.price_usd as decimal(18,2)) as revenue_usd,
    cast(i.cogs_usd as decimal(18,2)) as cost_usd,
    cast(i.price_usd as decimal(18,2))
        - cast(i.cogs_usd as decimal(18,2)) as gross_profit_usd
from {{ source('mysql', 'order_items') }} i
left join {{ source('mysql', 'products') }} p
    on i.product_id = p.product_id