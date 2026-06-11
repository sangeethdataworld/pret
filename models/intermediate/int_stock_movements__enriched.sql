-- Enrich conformed movements with product master, classify direction, and express
-- cost in both local and group-reporting currency (GBP).
-- The transfer-out / transfer-in classification powers the A->B reconciliation DQ test
-- and the inter-shop-movement KPI.
--
-- Grain note (see README): AdventureWorks Production.TransactionHistory carries ProductID
-- but NO LocationID, so movements are product-attributed here. In real StarKIS,
-- StockMovements has explicit from_shop / to_shop and this model would additionally
-- join dim_location on those keys. We keep the model faithful to the actual source
-- rather than inventing a column.

with movements as (
    select * from {{ ref('int_stock_movements__unioned') }}
),

products as (
    select * from {{ ref('int_products__unioned') }}
),

-- Illustrative FX to group reporting currency. Real impl joins a dated rates table.
fx as (
    select 'GBP' as currency_code, 1.00 as rate_to_gbp
    union all select 'USD', 0.79
    union all select 'EUR', 0.85
    union all select 'HKD', 0.10
),

classified as (
    select
        m.*,
        case
            when m.movement_type = 'transfer' and m.quantity < 0 then 'transfer_out'
            when m.movement_type = 'transfer' and m.quantity > 0 then 'transfer_in'
            else m.movement_type
        end                     as movement_direction,
        abs(m.quantity)         as abs_quantity,
        date(m.movement_ts_utc) as movement_date
    from movements m
)

select
    c.market,
    c.source_transaction_id,
    c.reference_order_id,
    c.source_product_id,
    p.product_name,
    p.product_number,
    c.movement_type,
    c.movement_direction,
    c.quantity,
    c.abs_quantity,
    c.movement_date,
    c.movement_ts_local,
    c.movement_ts_utc,
    c.currency_code,
    c.unit_cost_local,
    round(c.unit_cost_local * fx.rate_to_gbp, 4)                  as unit_cost_gbp,
    round(c.abs_quantity * c.unit_cost_local * fx.rate_to_gbp, 4) as movement_value_gbp,
    c._loaded_at
from classified c
left join products p
    on c.market = p.market and c.source_product_id = p.source_product_id
left join fx
    on c.currency_code = fx.currency_code
