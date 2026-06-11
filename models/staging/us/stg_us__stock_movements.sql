-- US estate: SAME conformed output columns as UK, but the source differs --
-- snake_case table/columns, USD, and a UTC offset on local timestamps. All the
-- divergence is absorbed here; int_/silver/gold never know the markets differed.

with source as (
    select * from {{ source('raw_us', 'transaction_history') }}
),

renamed as (
    select
        'us'                                          as market,
        transaction_id                                as source_transaction_id,
        product_id                                    as source_product_id,
        reference_order_id                            as reference_order_id,
        case transaction_type
            when 'PROD' then 'production'   -- US uses long codes vs UK single char
            when 'SALE' then 'sale'
            when 'XFER' then 'transfer'
            else 'other'
        end                                           as movement_type,
        qty                                           as quantity,
        cast(actual_cost as {{ type_number(18, 4) }})            as unit_cost_local,
        'USD'                                          as currency_code,
        cast(transaction_dt as {{ type_timestamp_ntz() }})         as movement_ts_local,
        -- US local → UTC (illustrative single offset; real impl uses tz table)
        {{ local_to_utc('America/New_York', 'cast(transaction_dt as ' ~ type_timestamp_ntz() ~ ')') }}    as movement_ts_utc,
        _fivetran_synced                              as _loaded_at
    from source
)

select * from renamed
