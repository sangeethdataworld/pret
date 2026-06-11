-- RECONCILIATION TEST (completeness) — silver -> gold must not lose rows.
-- Row-count parity per market between the conformed silver stream and the gold fact.
-- This is reconciliation checkpoint #3 from strategy §5.1, expressed as a test that
-- gates the release. Any market with a count mismatch is returned (a failure).

with silver_counts as (
    select market, count(*) as silver_rows
    from {{ ref('int_stock_movements__unioned') }}
    group by 1
),

gold_counts as (
    select market, count(*) as gold_rows
    from {{ ref('fct_stock_movement') }}
    group by 1
)

select
    coalesce(s.market, g.market) as market,
    s.silver_rows,
    g.gold_rows,
    coalesce(s.silver_rows, 0) - coalesce(g.gold_rows, 0) as missing_rows
from silver_counts s
full outer join gold_counts g on s.market = g.market
where coalesce(s.silver_rows, 0) <> coalesce(g.gold_rows, 0)
