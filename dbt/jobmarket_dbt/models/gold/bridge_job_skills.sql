-- BRIDGE: many-to-many link between jobs and skills.

select distinct
    s.job_key,
    k.skill_key
from {{ ref('silver_job_skills') }} s
join {{ ref('dim_skill') }} k
    on s.skill = k.skill
