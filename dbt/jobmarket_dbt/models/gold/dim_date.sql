select
    convert(int, convert(char(8), scraped_date, 112))             as date_key,
    scraped_date                                                  as full_date,
    year(scraped_date)                                            as year,
    datepart(quarter, scraped_date)                               as quarter,
    month(scraped_date)                                           as month_number,
    datename(month, scraped_date)                                 as month_name,
    datename(weekday, scraped_date)                               as day_name,
    datefromparts(year(scraped_date), month(scraped_date), 1)     as month_start
from (select distinct scraped_date from {{ ref('silver_jobs') }}) d
