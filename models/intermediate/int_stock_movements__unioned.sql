-- Conform + union every market into one stream. This is the moment of consolidation:
-- because each stg_<market>__stock_movements already emits the identical contract,
-- the union is trivial and adding a market (FR/HK) is one entry in var('markets').
-- Strategy §2.2 — "do the hard integration once, both cuts fall out."

{% set markets = var('markets') %}

{% for market in markets %}
select
    market,
    source_transaction_id,
    source_product_id,
    reference_order_id,
    movement_type,
    quantity,
    unit_cost_local,
    currency_code,
    movement_ts_local,
    movement_ts_utc,
    _loaded_at
from {{ ref('stg_' ~ market ~ '__stock_movements') }}
{% if not loop.last %}union all{% endif %}
{% endfor %}
