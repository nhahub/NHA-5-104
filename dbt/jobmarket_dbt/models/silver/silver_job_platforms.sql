-- SILVER: one row per (job, site it was posted on).
-- Uses ALL rows of raw (every scrape day), so a job that appeared on
-- two sites (e.g. BeBee and Trabajo.org) gets two rows here.

select distinct
    lower(convert(char(32), hashbytes('MD5', r.job_id), 2)) as job_key,
    ltrim(rtrim(r.via))                                      as platform
from {{ source('raw', 'job_market') }} r
where r.via is not null
  and ltrim(rtrim(r.via)) <> ''
