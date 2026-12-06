-- SILVER: one row per (job, skill).
-- skills_list is JSON text in raw (e.g. ["SQL","python"]); OPENJSON opens it.
-- Jobs with an empty list ([]) produce no rows.

select distinct
    j.job_key,
    s.[value] as skill
from {{ ref('silver_jobs') }} j
join {{ source('raw', 'job_market') }} r
    on r.row_id = j.row_id
cross apply openjson(r.skills_list) s
where s.[value] is not null
