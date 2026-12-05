{{
    config(
        materialized='incremental',
        unique_key='order_id'
    )
}}

with orders as (
    select * from {{ ref('stg_orders') }}
),
order_metrics as (
    select * from {{ ref('int_order_metrics') }}
)
select
    o.order_id,
    o.customer_id,
    o.order_status,
    o.purchased_at,
    o.delivered_at,
    o.estimated_delivery_at,
    {{ calculate_delivery_delay('o.delivered_at', 'o.estimated_delivery_at') }} as days_delivery_delay,
    coalesce(om.total_items, 0) as total_items,
    coalesce(om.total_item_value, 0) as total_item_value,
    coalesce(om.total_freight, 0) as total_freight,
    (coalesce(om.total_item_value, 0) + coalesce(om.total_freight, 0)) as total_order_value
from orders o
left join order_metrics om on o.order_id = om.order_id

{% if is_incremental() %}
  where o.purchased_at >= (select max(purchased_at) from {{ this }})
{% endif %}