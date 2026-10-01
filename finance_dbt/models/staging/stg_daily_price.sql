{{ config(materialized="view") }}
with
    source_data as (
        select *
        from {{ source("external_files", "DailyPrice") }}
        {% if var("target_date", "all") != "all" %}
            where cast("Price Date" as string) <= '{{ var("target_date") }}'
        {% endif %}
    )
select
    upper("Symbol") as symbol,
    cast("Price Date" as date) as price_date,
    cast("Close Price" as double) as close_price
from source_data
