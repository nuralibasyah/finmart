{{ config(materialized="table") }}

with
    daily_prices as (

        select symbol, price_date, close_price from {{ ref("stg_daily_prices") }}

    ),

    financial_reports as (

        select
            symbol,
            period_end_date,
            filing_date,
            fiscal_year,
            quarter,
            revenue,
            net_income,
            eps_diluted

        from {{ ref("stg_financial_report") }}

    ),

    ttm_reports as (

        select
            p.symbol,
            p.price_date,
            p.close_price,

            f.period_end_date,
            f.filing_date,
            f.eps_diluted,

            row_number() over (
                partition by p.symbol, p.price_date order by f.period_end_date desc
            ) as quarter_rank

        from daily_prices p

        left join
            financial_reports f on p.symbol = f.symbol and f.filing_date <= p.price_date

    ),

    ttm_calculation as (

        select symbol, price_date, close_price, sum(eps_diluted) as eps_ttm

        from ttm_reports

        where quarter_rank <= 4

        group by symbol, price_date, close_price

    ),

    final as (

        select
            symbol,
            price_date,
            close_price,
            eps_ttm,

            case when eps_ttm > 0 then close_price / eps_ttm else null end as pe_ratio

        from ttm_calculation

    )

select *
from final
