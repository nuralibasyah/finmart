{{ config(materialized="table") }}

with
    date_range as (

        select min(price_date) as min_date, max(price_date) as max_date

        from {{ ref("stg_daily_prices") }}

    ),

    calendar as (

        select
            unnest(generate_series(min_date, max_date, interval '1 day'))::date
            as date_day

        from date_range

    ),

    final as (

        select
            cast(strftime(date_day, '%Y%m%d') as integer) as date_key,

            date_day,

            extract(year from date_day)::integer as year,
            extract(month from date_day)::integer as month,
            extract(day from date_day)::integer as day,

            extract(quarter from date_day)::integer as quarter,

            extract(dayofweek from date_day)::integer as day_of_week

        from calendar

    )

select *
from final
