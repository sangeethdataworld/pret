-- Expected on-hand stock by product + location. The "expected" side of variance.
with source as (
    select * from {{ source('raw_uk', 'productinventory') }}
)

select
    'uk'             as market,
    productid        as source_product_id,
    locationid       as source_location_id,
    quantity         as on_hand_quantity,
    _fivetran_synced as _loaded_at
from source
