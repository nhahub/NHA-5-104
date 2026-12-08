-- BRIDGE: many-to-many link between jobs and the sites they were posted on.
-- Only jobs that exist in the fact table are kept.

select distinct
    p.job_key,
    d.platform_key
from {{ ref('silver_job_platforms') }} p
join {{ ref('dim_platform') }} d
    on p.platform = d.platform
join {{ ref('silver_jobs') }} j
    on p.job_key = j.job_key
