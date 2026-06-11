with source as (
    select * from {{ source('raw_us', 'location') }}
)

select
    'us'                             as market,
    location_id                      as source_location_id,
    location_name                    as location_name,
    cast(cost_rate as {{ type_number(18, 4) }}) as cost_rate_local,
    _fivetran_synced                 as _loaded_at
from source
