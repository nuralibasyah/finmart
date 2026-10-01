{% macro get_valuation_status(zscore_column) %}

    {% set undervalued_threshold = -1.0 %}
    {% set overvalued_threshold = 1.0 %}

    case
        when {{ zscore_column }} <= {{ undervalued_threshold }}
        then 'Relatively Cheap'
        when {{ zscore_column }} >= {{ overvalued_threshold }}
        then 'Relatively Expensive'
        else 'Normal'
    end
{% endmacro %}
