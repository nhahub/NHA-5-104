-- SILVER: one row per job.
-- The same job (job_key) can be in raw several times (different scrape days);
-- we keep the most recent one.  To keep the FIRST appearance instead,
-- change "desc" to "asc" in the order by below.

with base as (
    select
        row_id,
        lower(convert(char(32), hashbytes('MD5', job_id), 2)) as job_key,
        title,
        seniority_level,
        company_name,
        location,
        via                                   as platform,
        cast(work_from_home as bit)           as is_remote,
        primary_schedule,
        try_cast(date_time as datetime2)      as scraped_at,
        posted_at,
        cast(has_salary as bit)               as has_salary,
        salary_tier,
        salary_rate,
        salary_avg,
        salary_min,
        salary_max,
        salary_yearly_std,
        salary_monthly_std,
        salary_weekly_std,
        salary_hourly_std,
        skills_count
    from {{ source('raw', 'job_market') }}
),

ranked as (
    select
        *,
        row_number() over (
            partition by job_key
            order by scraped_at desc, row_id desc
        ) as rn
    from base
)

select
    row_id,
    job_key,
    title,
    seniority_level,
    company_name,
    location,
    platform,
    is_remote,
    primary_schedule,
    scraped_at,
    cast(scraped_at as date) as scraped_date,
    posted_at,
    has_salary,
    salary_tier,
    salary_rate,
    salary_avg,
    salary_min,
    salary_max,
    salary_yearly_std,
    salary_monthly_std,
    salary_weekly_std,
    salary_hourly_std,
    skills_count
from ranked
where rn = 1
