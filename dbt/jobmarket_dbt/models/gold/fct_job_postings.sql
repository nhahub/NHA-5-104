-- FACT: one row per job = dimension keys + measures + a few job attributes.
-- Sites are NOT here: a job can be on several sites, see bridge_job_platforms.

select
    j.job_key,
    j.title,
    j.seniority_level,
    j.primary_schedule,
    j.is_remote,
    j.has_salary,
    j.salary_tier,
    j.salary_rate,
    c.company_key,
    l.location_key,
    convert(int, convert(char(8), j.scraped_date, 112)) as date_key,
    j.salary_avg,
    j.salary_min,
    j.salary_max,
    j.salary_yearly_std,
    j.salary_monthly_std,
    j.salary_weekly_std,
    j.salary_hourly_std,
    j.skills_count
from {{ ref('silver_jobs') }} j
join {{ ref('dim_company') }}  c on j.company_name = c.company_name
join {{ ref('dim_location') }} l on j.location     = l.location
