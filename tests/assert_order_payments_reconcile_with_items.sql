select
    order_id,
    total_item_value,
    total_freight,
    total_order_value,
    abs(total_order_value - (total_item_value + total_freight)) as discrepancy
from {{ ref('fct_orders_incremental') }}
where order_status = 'delivered'
  and total_order_value is not null
  and total_item_value is not null
  and abs(total_order_value - (total_item_value + total_freight)) > 0.05s