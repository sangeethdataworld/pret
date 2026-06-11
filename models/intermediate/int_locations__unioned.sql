{% set markets = var('markets') %}

{% for market in markets %}
select
    market,
    source_location_id,
    location_name,
    cost_rate_local,
    _loaded_at
from {{ ref('stg_' ~ market ~ '__locations') }}
{% if not loop.last %}union all{% endif %}
{% endfor %}
