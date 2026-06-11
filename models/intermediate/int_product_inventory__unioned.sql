{% set markets = var('markets') %}

{% for market in markets %}
select
    market,
    source_product_id,
    source_location_id,
    on_hand_quantity,
    _loaded_at
from {{ ref('stg_' ~ market ~ '__product_inventory') }}
{% if not loop.last %}union all{% endif %}
{% endfor %}
