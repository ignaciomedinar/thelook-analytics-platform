{#-
    The source contains rows dated a few days ahead, because it is synthetic.
    Marts keep only what has already happened, so every metric is "as of now".
-#}
{% macro is_not_future(column) -%}
    {{ column }} <= current_timestamp()
{%- endmacro %}
