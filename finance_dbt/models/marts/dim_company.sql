{{ config(materialized="table") }}

with
    company as (

        select distinct symbol, company_name, sector
        from {{ ref("stg_financial_report") }}

    ),

    numbered as (

        select
            row_number() over (order by symbol) as company_key,
            symbol,
            company_name,
            sector
        from company

    )

select *
from numbered
