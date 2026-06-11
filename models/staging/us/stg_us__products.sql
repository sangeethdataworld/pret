with source as (
    select * from {{ source('raw_us', 'product') }}
)

select
    'us'                                 as market,
    product_id                           as source_product_id,
    product_name                         as product_name,
    product_number                       as product_number,
    subcategory_id                       as subcategory_id,
    cast(standard_cost as {{ type_number(18, 4) }}) as standard_cost_local,
    'USD'                                as currency_code,
    _fivetran_synced                     as _loaded_at
from source
