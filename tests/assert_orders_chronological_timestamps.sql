select
    order_id,
    purchased_at,
    delivered_at
from {{ ref('fct_orders_incremental') }}
where delivered_at is not null
  and purchased_at is not null
  and delivered_at < purchased_at