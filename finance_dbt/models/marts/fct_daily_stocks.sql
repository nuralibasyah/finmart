{{ config(materialized="incremental", unique_key=["company_key", "date_key"]) }}

with
    daily_statistics as (

        select
            symbol,
            price_date,
            close_price,
            eps_ttm,
            pe_ratio,
            pe_3y_avg,
            pe_3y_std,
            pe_zscore

        from {{ ref("int_pe_statistics") }}

    ),

    companies as (select company_key, symbol from {{ ref("dim_company") }}),

    dates as (select date_key, date_day from {{ ref("dim_date") }}),

    joined as (

        select
            d.date_key,
            c.company_key,

            s.close_price,
            s.eps_ttm,
            s.pe_ratio,
            s.pe_3y_avg,
            s.pe_3y_std,
            s.pe_zscore,

            s.price_date

        from daily_statistics s

        inner join companies c on s.symbol = c.symbol

        inner join dates d on s.price_date = d.date_day

    ),

    final as (

        select
            date_key,
            company_key,
            close_price,
            eps_ttm,
            pe_ratio,
            pe_3y_avg,
            pe_3y_std,
            pe_zscore

        from joined

        {% if is_incremental() %}

            where date_key > (select max(date_key) from {{ this }})

        {% endif %}

    )

select *
from final
