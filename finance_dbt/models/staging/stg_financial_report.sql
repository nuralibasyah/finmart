{{ config(materialized="view") }}
with source_data as (select * from {{ source("external_files", "FinancialReport") }})
select
    upper("Symbol") as symbol,
    cast("Company Name" as string) as company_name,
    cast("Sector" as string) as sector,
    cast("Period End Date" as date) as period_end_date,
    cast("Filing Date" as date) as filing_date,
    cast("Fiscal Year" as integer) as fiscal_year,
    upper("Quarter") as quarter,
    cast("Revenue" as double) as revenue,
    cast("Net Income" as double) as net_income,
    cast("EPS Diluted" as double) as eps_diluted

from source_data
