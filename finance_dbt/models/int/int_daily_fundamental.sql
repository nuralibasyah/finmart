with
    financial_report as (select * from {{ ref("stg_financial_report") }}),

    daily_price as (select * from {{ ref("stg_daily_price") }})

select
    financial_report.symbol,
    financial_report.company_name,
    financial_report.sector,
    financial_report.period_end_date,
    financial_report.filing_date,
    financial_report.fiscal_year,
    financial_report.quarter,
    financial_report.revenue,
    financial_report.net_income,
    financial_report.eps_diluted,
    daily_price.close_price
from financial_report
left join
    daily_price
    on financial_report.symbol = daily_price.symbol
    and financial_report.filing_date = daily_price.price_date
