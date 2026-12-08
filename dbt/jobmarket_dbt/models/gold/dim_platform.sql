-- built from the bridge source so that EVERY site is included,
-- not only the site of the row kept in silver_jobs
select
    row_number() over (order by platform) as platform_key,
    platform
from (select distinct platform from {{ ref('silver_job_platforms') }}) p
