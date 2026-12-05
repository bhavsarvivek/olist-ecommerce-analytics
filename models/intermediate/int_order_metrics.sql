with order_items as (
    select
        order_id,
        count(order_item_id) as total_items,
        sum(item_price) as total_item_value,
        sum(freight_value) as total_freight,
        count(distinct seller_id) as total_sellers
    from {{ ref('stg_order_items') }}
    group by 1
)
select * from order_items