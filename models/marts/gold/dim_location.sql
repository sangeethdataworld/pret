-- Conformed location (shop) dimension across all markets.
with locations as (
    select * from {{ ref('int_locations__unioned') }}
)

select
    {{ market_surrogate_key('market', ['source_location_id']) }} as location_sk,
    market,
    source_location_id,
    location_name,
    cost_rate_local
from locations
