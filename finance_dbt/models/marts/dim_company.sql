{{ config(materialized="table") }}

with
    current_company as (

        select symbol, company_name, sector
        from {{ ref("snapshot_company") }}
        where dbt_valid_to is null

    ),

    numbered as (

        select
            {{ dbt_utils.generate_surrogate_key(["symbol"]) }} as company_key,
            symbol,
            company_name,
            sector
        from current_company

    )

select *
from numbered
