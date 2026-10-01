{% macro calculate_zscore(value_col, mean_col, std_col) %}
    ({{ value_col }} - {{ mean_col }}) / nullif({{ std_col }}, 0)
{% endmacro %}
