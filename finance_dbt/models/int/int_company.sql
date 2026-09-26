{{ config(materialized="ephemeral") }}

select distinct symbol, company_name, sector
from {{ ref("stg_financial_report") }}
