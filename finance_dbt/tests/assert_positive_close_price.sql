select date_key, company_key, close_price
from {{ ref("fct_daily_stocks") }}
where close_price <= 0
