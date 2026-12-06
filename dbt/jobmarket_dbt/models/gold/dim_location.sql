-- location comes as "City, ST", "United States", "Anywhere" or "Unknown"

with locs as (
    select distinct location from {{ ref('silver_jobs') }}
)

select
    row_number() over (order by location) as location_key,
    location,
    case
        when location = 'Anywhere'      then 'Anywhere'
        when location = 'United States' then 'Country'
        when location = 'Unknown'       then 'Unknown'
        when location like '%,%'        then 'City'
        else 'Other'
    end as location_type,
    case when location like '%,%'
         then ltrim(rtrim(left(location, charindex(',', location) - 1)))
    end as city,
    case when location like '%,%'
         then ltrim(rtrim(substring(location, charindex(',', location) + 1, 50)))
    end as state
from locs
