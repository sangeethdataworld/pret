{% set markets = var('markets') %}

{% for market in markets %}
select
    market,
    source_product_id,
    product_name,
    product_number,
    subcategory_id,
    standard_cost_local,
    currency_code,
    _loaded_at
from {{ ref('stg_' ~ market ~ '__products') }}
{% if not loop.last %}union all{% endif %}
{% endfor %}
