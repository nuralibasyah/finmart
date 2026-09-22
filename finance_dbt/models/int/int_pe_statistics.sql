{{ config(materialized="table") }}

with
    daily_fundamental as (

        select symbol, price_date, close_price, eps_ttm, pe_ratio

        from {{ ref("int_daily_fundamental") }}

    ),

    historical_pe as (

        select
            symbol,
            price_date,
            close_price,
            eps_ttm,
            pe_ratio,

            avg(pe_ratio) over (
                partition by symbol
                order by
                    price_date
                    range between interval '3 years' preceding and current row
            ) as pe_3y_avg,

            stddev_samp(pe_ratio) over (
                partition by symbol
                order by
                    price_date
                    range between interval '3 years' preceding and current row
            ) as pe_3y_std

        from daily_fundamental

        where pe_ratio is not null

    ),

    with_zscore as (

        select
            *,
            case
                when pe_3y_std > 0 then (pe_ratio - pe_3y_avg) / pe_3y_std else null
            end as pe_zscore

        from historical_pe

    )

select
    symbol, price_date, close_price, eps_ttm, pe_ratio, pe_3y_avg, pe_3y_std, pe_zscore

from with_zscore
