with source as (
    select * from {{ source('raw_uk', 'location') }}
)

select
    'uk'                            as market,
    locationid                      as source_location_id,
    name                            as location_name,
    cast(costrate as {{ type_number(18, 4) }}) as cost_rate_local,
    _fivetran_synced                as _loaded_at
from source
