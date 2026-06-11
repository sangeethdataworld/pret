-- UK stock movements: type, rename to the conformed contract, tag market.
-- Per-market quirks (column names, transaction-type codes) are resolved HERE so that
-- everything downstream sees one shape. Strategy §2.2 (separation at staging).

with source as (
    select * from {{ source('raw_uk', 'transactionhistory') }}
),

renamed as (
    select
        'uk'                                    as market,
        transactionid                           as source_transaction_id,
        productid                               as source_product_id,
        referenceorderid                        as reference_order_id,
        -- conform AdventureWorks transaction-type codes to a stable vocabulary
        case transactiontype
            when 'P' then 'production'
            when 'S' then 'sale'
            when 'W' then 'transfer' -- 'W'=WorkOrder, treated as inter-location movement
            else 'other'
        end                                     as movement_type,
        quantity                                as quantity,
        cast(actualcost as {{ type_number(18, 4) }})       as unit_cost_local,
        'GBP'                                    as currency_code,
        cast(transactiondate as {{ type_timestamp_ntz() }})  as movement_ts_local,
        cast(transactiondate as {{ type_timestamp_ntz() }})  as movement_ts_utc, -- UK ~ UTC; offset applied per market
        _fivetran_synced                        as _loaded_at
    from source
)

select * from renamed
