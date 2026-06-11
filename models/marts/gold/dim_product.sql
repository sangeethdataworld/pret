
with products as (
    select * from {{ ref('int_products__unioned') }}
)

select
    {{ market_surrogate_key('market', ['source_product_id']) }} as product_sk,
    market,
    source_product_id,
    product_name,
    product_number,
    subcategory_id,
    standard_cost_local,
    currency_code
from products
