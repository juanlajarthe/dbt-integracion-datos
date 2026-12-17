with source as (

    select *
    from {{ source('mysql', 'orders') }}

),

renamed as (

    select
        cast(order_id as bigint) as order_id,
        cast(user_id as bigint) as user_id,
        cast(primary_product_id as bigint) as primary_product_id,
        cast(website_session_id as bigint) as website_session_id,
        cast(created_at as timestamp) as order_created_at,
        cast(items_purchased as bigint) as items_purchased,
        cast(price_usd as decimal(18,2)) as revenue_usd,
        cast(cogs_usd as decimal(18,2)) as cost_usd,
        _airbyte_extracted_at as loaded_at
    from source

)

select * from renamed