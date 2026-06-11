-- Conformed stock-movement fact at movement grain, market-tagged, incremental to hold

{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'merge',
        unique_key = 'stock_movement_sk'
    )
}}

with enriched as (
    select * from {{ ref('int_stock_movements__enriched') }}

    {% if is_incremental() %}
    -- only process rows landed since the last run; CDC + this filter = bounded runtime
    where _loaded_at > (select coalesce(max(_loaded_at), '1900-01-01') from {{ this }})
    {% endif %}
)

select
    {{ market_surrogate_key('market', ['source_transaction_id']) }} as stock_movement_sk,
    {{ market_surrogate_key('market', ['source_product_id']) }}     as product_sk,
    market,
    source_transaction_id,
    reference_order_id,
    source_product_id,
    movement_type,
    movement_direction,
    quantity,
    abs_quantity,
    movement_date,
    movement_ts_local,
    movement_ts_utc,
    currency_code,
    unit_cost_local,
    unit_cost_gbp,
    movement_value_gbp,
    _loaded_at
from enriched
