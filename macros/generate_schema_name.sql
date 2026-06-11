{#
  Verbatim schema naming.

  A custom +schema is used exactly as written, on every target. This keeps the
  physical layout clean and identical across Snowflake and the local DuckDB demo:

    RAW.UK_STARKIS / RAW.US_STARKIS   <- bronze landing (Fivetran in prod; dbt seed here)
    ANALYTICS.STAGING / INTERMEDIATE / SILVER / GOLD

  The dbt source() definitions (database: raw, schema: uk_starkis) therefore resolve
  directly to the loaded data, and models land in tidy, predictable schemas.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
