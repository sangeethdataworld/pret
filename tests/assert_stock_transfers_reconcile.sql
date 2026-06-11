-- RECONCILIATION TEST — the engineering embodiment of the business sign-off gate.
-- "Does what leaves location A match what arrives at location B?"
--
-- For every inter-shop transfer (paired on market + reference_order + product + day),
-- quantity OUT must equal quantity IN within the agreed tolerance. Any row returned
-- is a failure: stock left A but did not fully arrive at B (loss, theft, miskey, or a
-- pipeline defect). Financial-integrity severity => blocks the gold release (strategy §5.4b).
--
-- In real StarKIS, from_shop/to_shop are explicit and the pairing is a single row;
-- here we pair the signed transfer_out / transfer_in legs (README grain note).

with transfers as (
    select
        market,
        reference_order_id,
        source_product_id,
        movement_date,
        sum(case when movement_direction = 'transfer_out' then abs_quantity else 0 end) as qty_out,
        sum(case when movement_direction = 'transfer_in'  then abs_quantity else 0 end) as qty_in
    from {{ ref('fct_stock_movement') }}
    where movement_direction in ('transfer_out', 'transfer_in')
    group by 1, 2, 3, 4
)

select
    market,
    reference_order_id,
    source_product_id,
    movement_date,
    qty_out,
    qty_in,
    qty_out - qty_in as unreconciled_qty
from transfers
-- tolerance: transfers must balance to within 0.5 units (business-agreed)
where abs(qty_out - qty_in) > 0.5
