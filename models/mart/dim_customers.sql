with customers as (
    select * from {{ ref('stg_customers') }}
),
orders as (
    select * from {{ ref('stg_orders') }}
),
order_items as (
    select * from {{ ref('int_order_metrics') }}
),
customer_orders as (
    select
        c.customer_unique_id,
        min(o.purchased_at) as first_order_at,
        max(o.purchased_at) as most_recent_order_at,
        count(distinct o.order_id) as total_orders,
        sum(coalesce(oi.total_item_value, 0)) as lifetime_spend
    from customers c
    join orders o on c.customer_id = o.customer_id
    left join order_items oi on o.order_id = oi.order_id
    group by 1
)
select
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    co.first_order_at,
    co.most_recent_order_at,
    coalesce(co.total_orders, 0) as total_orders,
    coalesce(co.lifetime_spend, 0) as lifetime_spend,
    case when co.total_orders > 1 then true else false end as is_repeat_buyer
from (select distinct customer_unique_id, customer_city, customer_state from customers) c
left join customer_orders co on c.customer_unique_id = co.customer_unique_id