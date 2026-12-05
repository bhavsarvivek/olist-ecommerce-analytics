with products as (
    select * from {{ source('olist_raw', 'raw_products') }}
),
translation as (
    select * from {{ source('olist_raw', 'product_category_name_translation') }}
)
select
    p.product_id,
    coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as category_name,
    cast(p.product_name_lenght as integer) as name_length,
    cast(p.product_weight_g as numeric) as weight_grams
from products p
left join translation t on p.product_category_name = t.product_category_name

