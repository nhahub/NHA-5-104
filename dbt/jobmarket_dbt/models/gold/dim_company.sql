select
    row_number() over (order by company_name) as company_key,
    company_name
from (select distinct company_name from {{ ref('silver_jobs') }}) c
