with source as (
    select * from {{ source('raw_us', 'product_inventory') }}
)

select
    'us'             as market,
    product_id       as source_product_id,
    location_id      as source_location_id,
    qty_on_hand      as on_hand_quantity,
    _fivetran_synced as _loaded_at
from source
