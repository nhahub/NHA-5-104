{# Builds models in schemas named exactly `silver` and `gold`
   (without this dbt would name them dbo_silver / dbo_gold). #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
