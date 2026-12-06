select
    row_number() over (order by skill) as skill_key,
    skill
from (select distinct skill from {{ ref('silver_job_skills') }}) s
