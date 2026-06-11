-- GOLD: shop / product stock variance (Appendix B — supply chain "stock variance
-- against expected", and operational "waste/variance" reporting).
--
-- KPI DEFINITION (signed off by: Supply Chain data owner — see _gold__models.yml):
--   expected_on_hand_qty = system on-hand from ProductInventory (StarKIS StockCounts)
--   net_movement_qty     = net booked movements from fct_stock_movement
--                          (production + transfers_in - sales - transfers_out)
--   variance_qty         = expected_on_hand_qty - net_movement_qty
--   variance_pct         = variance_qty / nullif(expected_on_hand_qty, 0) * 100
--   is_breach            = abs(variance_pct) > business tolerance (var, default 1%)
--
-- Reads silver only. Power BI (F64) and Sigma read THIS, never the layers below.

-- Model CONTRACT (column list + types in _gold__models.yml) is ENFORCED on the real
-- Snowflake target so a breaking change to gold cannot ship silently (strategy §2.4).
-- It is relaxed only on the local DuckDB demo, where Snowflake type names (number)
-- don't exist; the 29 schema + reconciliation tests still validate the logic there.
{{ config(contract={'enforced': target.type != 'duckdb'}) }}

with inventory as (
    select
        market,
        source_product_id,
        sum(on_hand_quantity) as expected_on_hand_qty
    from {{ ref('int_product_inventory__unioned') }}
    group by 1, 2
),

movements as (
    select
        market,
        source_product_id,
        sum(
            case
                when movement_direction in ('production', 'transfer_in') then abs_quantity
                when movement_direction in ('sale', 'transfer_out')     then -abs_quantity
                else 0
            end
        ) as net_movement_qty,
        sum(movement_value_gbp) as total_movement_value_gbp
    from {{ ref('fct_stock_movement') }}
    group by 1, 2
),

joined as (
    select
        coalesce(i.market, m.market)                       as market,
        coalesce(i.source_product_id, m.source_product_id) as source_product_id,
        coalesce(i.expected_on_hand_qty, 0)                as expected_on_hand_qty,
        coalesce(m.net_movement_qty, 0)                    as net_movement_qty,
        coalesce(m.total_movement_value_gbp, 0)            as total_movement_value_gbp
    from inventory i
    full outer join movements m
        on i.market = m.market
        and i.source_product_id = m.source_product_id
),

final as (
    select
        j.market,
        j.source_product_id,
        p.product_name,
        p.product_number,
        j.expected_on_hand_qty,
        j.net_movement_qty,
        j.expected_on_hand_qty - j.net_movement_qty as variance_qty,
        round(
            (j.expected_on_hand_qty - j.net_movement_qty)
            / nullif(j.expected_on_hand_qty, 0) * 100, 2
        ) as variance_pct,
        j.total_movement_value_gbp,
        abs(
            (j.expected_on_hand_qty - j.net_movement_qty)
            / nullif(j.expected_on_hand_qty, 0) * 100
        ) > {{ var('stock_variance_tolerance_pct') }} as is_breach
    from joined j
    left join {{ ref('dim_product') }} p
        on j.market = p.market and j.source_product_id = p.source_product_id
)

select * from final
