{{ config(materialized="view") }}

with
    fact_data as (

        select
            f.date_key,
            f.company_key,
            f.close_price,
            f.eps_ttm,
            f.pe_ratio,
            f.pe_3y_avg,
            f.pe_3y_std,
            f.pe_zscore,

            d.date_day as valuation_date,
            c.symbol

        from {{ ref("fct_daily_stocks") }} f

        inner join {{ ref("dim_date") }} d on f.date_key = d.date_key

        inner join {{ ref("dim_company") }} c on f.company_key = c.company_key

    ),

    latest_date as (select max(valuation_date) as valuation_date from fact_data),

    latest_valuation as (

        select
            f.symbol,
            f.valuation_date,
            round(f.close_price, 2) as close_price,
            round(f.eps_ttm, 2) as eps_ttm,
            round(f.pe_ratio, 2) as pe_ratio,
            round(f.pe_3y_avg, 2) as pe_3y_avg,
            round(f.pe_zscore, 2) as pe_zscore

        from fact_data f

        inner join latest_date l on f.valuation_date = l.valuation_date

    ),

    classified as (

        select
            *,

            case
                when pe_zscore <= -1
                then 'Relatively Cheap'

                when pe_zscore >= 1
                then 'Relatively Expensive'

                else 'Normal'
            end as valuation_status

        from latest_valuation

    )

select *
from classified
