{#
  Target-aware type / function shims so the SAME models run on Snowflake (the real
  target) AND on DuckDB (the zero-cloud local demo).

  On Snowflake these emit byte-identical SQL to the original hand-written code
  (timestamp_ntz, number(p,s), convert_timezone). On DuckDB they emit the portable
  equivalent (timestamp, decimal(p,s), AT TIME ZONE). This keeps the deliverable's
  behaviour on the genuine target unchanged while letting it be validated locally.
#}

{% macro type_timestamp_ntz() -%}
    {%- if target.type == 'duckdb' -%}timestamp{%- else -%}timestamp_ntz{%- endif -%}
{%- endmacro %}

{% macro type_number(precision=18, scale=4) -%}
    {%- if target.type == 'duckdb' -%}decimal({{ precision }}, {{ scale }}){%- else -%}number({{ precision }}, {{ scale }}){%- endif -%}
{%- endmacro %}

{% macro local_to_utc(tz, col) -%}
    {%- if target.type == 'duckdb' -%}
        ((({{ col }}) at time zone '{{ tz }}') at time zone 'UTC')
    {%- else -%}
        convert_timezone('{{ tz }}', 'UTC', {{ col }})
    {%- endif -%}
{%- endmacro %}
