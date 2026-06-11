{#
  Market-scoped surrogate key.

  Shop / product / location IDs repeat across the four markets (a UK shop 101 and a
  US shop 101 are different shops). Every conformed key is therefore namespaced by
  market before hashing, so consolidation at gold can never collide. See strategy §2.2.
#}
{% macro market_surrogate_key(market_col, business_key_cols) %}
    {%- set keys = [market_col] + business_key_cols -%}
    {{ dbt_utils.generate_surrogate_key(keys) }}
{% endmacro %}
