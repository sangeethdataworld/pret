with source as (
    select * from {{ source('raw_uk', 'product') }}
)

select
    'uk'                                as market,
    productid                           as source_product_id,
    name                                as product_name,
    productnumber                       as product_number,
    productsubcategoryid                as subcategory_id,
    cast(standardcost as {{ type_number(18, 4) }}) as standard_cost_local,
    'GBP'                               as currency_code,
    _fivetran_synced                    as _loaded_at
from source
