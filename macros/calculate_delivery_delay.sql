{% macro calculate_delivery_delay(delivered_col, estimated_col) %}
    date_diff('day', cast({{ estimated_col }} as date), cast({{ delivered_col }} as date))
{% endmacro %}