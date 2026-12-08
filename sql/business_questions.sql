/* =====================================================================
   business_questions.sql
   Data Analyst Job Market - SQL Analytics & Data Quality
   Database : job_market_db   (SQL Server)
   Layers   : silver.*  and  gold.*  (built by dbt)
   Run AFTER:  dbt run  +  dbt test
   Tip      : in SSMS, select ONE query (or section) and press F5 to run
              only that part. Pressing F5 with nothing selected runs the
              whole file and gives many result tabs.
   ===================================================================== */

USE job_market_db;
GO

/* =====================================================================
   PART 0 - DATA QUALITY CHECKS  (run these first)
   ===================================================================== */

-- DQ1. Row counts across layers (fact must equal distinct jobs in silver)
SELECT 'raw.job_market'                AS layer_table, COUNT(*) AS row_count FROM raw.job_market
UNION ALL SELECT 'silver.silver_jobs',          COUNT(*) FROM silver.silver_jobs
UNION ALL SELECT 'silver distinct job_key',     COUNT(DISTINCT job_key) FROM silver.silver_jobs
UNION ALL SELECT 'gold.fct_job_postings',       COUNT(*) FROM gold.fct_job_postings
UNION ALL SELECT 'gold.dim_company',            COUNT(*) FROM gold.dim_company
UNION ALL SELECT 'gold.dim_location',           COUNT(*) FROM gold.dim_location
UNION ALL SELECT 'gold.dim_platform',           COUNT(*) FROM gold.dim_platform
UNION ALL SELECT 'gold.dim_skill',              COUNT(*) FROM gold.dim_skill
UNION ALL SELECT 'gold.bridge_job_skills',      COUNT(*) FROM gold.bridge_job_skills
UNION ALL SELECT 'gold.bridge_job_platforms',   COUNT(*) FROM gold.bridge_job_platforms;

-- DQ2. Silver rows lost when joining to dimensions (should return 0)
SELECT COUNT(*) AS jobs_lost_in_fact
FROM silver.silver_jobs j
WHERE NOT EXISTS (SELECT 1 FROM gold.fct_job_postings f WHERE f.job_key = j.job_key);

-- DQ3. Orphan keys in the fact table (all should return 0)
SELECT
    SUM(CASE WHEN c.company_key  IS NULL THEN 1 ELSE 0 END) AS orphan_company,
    SUM(CASE WHEN l.location_key IS NULL THEN 1 ELSE 0 END) AS orphan_location,
    SUM(CASE WHEN d.date_key     IS NULL THEN 1 ELSE 0 END) AS orphan_date
FROM gold.fct_job_postings f
LEFT JOIN gold.dim_company  c ON f.company_key  = c.company_key
LEFT JOIN gold.dim_location l ON f.location_key = l.location_key
LEFT JOIN gold.dim_date     d ON f.date_key     = d.date_key;

-- DQ4. Salary sanity: range, nulls and consistency with has_salary
SELECT
    COUNT(*)                                                        AS total_jobs,
    SUM(CASE WHEN has_salary = 1 THEN 1 ELSE 0 END)                 AS jobs_with_salary,
    SUM(CASE WHEN has_salary = 1 AND salary_yearly_std IS NULL THEN 1 ELSE 0 END) AS flag_yes_but_null,
    SUM(CASE WHEN has_salary = 0 AND salary_yearly_std IS NOT NULL THEN 1 ELSE 0 END) AS flag_no_but_value,
    SUM(CASE WHEN salary_yearly_std < 10000   THEN 1 ELSE 0 END)    AS below_10k,
    SUM(CASE WHEN salary_yearly_std > 1000000 THEN 1 ELSE 0 END)    AS above_1m,
    MIN(salary_yearly_std)                                          AS min_yearly,
    MAX(salary_yearly_std)                                          AS max_yearly
FROM gold.fct_job_postings;

-- DQ5. Upper-tail outliers (IQR rule from the notebook: > 202,280 / year)
SELECT COUNT(*) AS outliers_above_202280
FROM gold.fct_job_postings
WHERE salary_yearly_std > 202280;

-- DQ5b. Look at the 20 highest salaries manually
SELECT TOP 20 job_key, title, seniority_level, salary_rate, salary_yearly_std
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL
ORDER BY salary_yearly_std DESC;

-- DQ6. Salary yearly vs hourly/monthly/weekly must agree (rounding tolerance)
SELECT COUNT(*) AS inconsistent_rows
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL
  AND ABS(salary_yearly_std / 2080.0 - salary_hourly_std) > 0.05;

-- DQ7. Duplicate keys in dimensions (all should return 0 rows)
SELECT company_name,  COUNT(*) AS n FROM gold.dim_company  GROUP BY company_name HAVING COUNT(*) > 1;
SELECT location,      COUNT(*) AS n FROM gold.dim_location GROUP BY location     HAVING COUNT(*) > 1;
SELECT platform,      COUNT(*) AS n FROM gold.dim_platform GROUP BY platform     HAVING COUNT(*) > 1;
SELECT skill,         COUNT(*) AS n FROM gold.dim_skill    GROUP BY skill        HAVING COUNT(*) > 1;

-- DQ8. Salary distribution by tier
SELECT salary_tier, COUNT(*) AS jobs
FROM gold.fct_job_postings
GROUP BY salary_tier
ORDER BY jobs DESC;


/* =====================================================================
   Q1. Most in-demand job titles
   ===================================================================== */
SELECT TOP 20
    title,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings
GROUP BY title
ORDER BY job_count DESC;

-- Q1b. By seniority level
SELECT
    seniority_level,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings
GROUP BY seniority_level
ORDER BY job_count DESC;


/* =====================================================================
   Q2. Geographic distribution of jobs
   ===================================================================== */
-- Q2a. By location type (City / Anywhere / Country / Unknown)
SELECT
    l.location_type,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings f
JOIN gold.dim_location l ON f.location_key = l.location_key
GROUP BY l.location_type
ORDER BY job_count DESC;

-- Q2b. Top 15 states (real cities only)
SELECT TOP 15
    l.state,
    COUNT(*) AS job_count
FROM gold.fct_job_postings f
JOIN gold.dim_location l ON f.location_key = l.location_key
WHERE l.location_type = 'City'
GROUP BY l.state
ORDER BY job_count DESC;

-- Q2c. Top 15 cities
SELECT TOP 15
    l.city, l.state,
    COUNT(*) AS job_count
FROM gold.fct_job_postings f
JOIN gold.dim_location l ON f.location_key = l.location_key
WHERE l.location_type = 'City'
GROUP BY l.city, l.state
ORDER BY job_count DESC;


/* =====================================================================
   Q3. Remote share and schedule (employment) type
   NOTE: work_from_home was filled with FALSE when missing in Python, so
   "On-site / not stated" means "not flagged as remote".
   ===================================================================== */
-- Q3a. Remote vs not remote
SELECT
    CASE WHEN is_remote = 1 THEN 'Remote' ELSE 'On-site / not stated' END AS work_mode,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings
GROUP BY CASE WHEN is_remote = 1 THEN 'Remote' ELSE 'On-site / not stated' END;

-- Q3b. Schedule type (primary schedule)
SELECT
    primary_schedule,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings
GROUP BY primary_schedule
ORDER BY job_count DESC;

-- Q3c. Remote share inside each schedule type
SELECT
    primary_schedule,
    COUNT(*) AS job_count,
    SUM(CASE WHEN is_remote = 1 THEN 1 ELSE 0 END) AS remote_jobs,
    CAST(100.0 * SUM(CASE WHEN is_remote = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS remote_pct
FROM gold.fct_job_postings
GROUP BY primary_schedule
ORDER BY job_count DESC;


/* =====================================================================
   Q4. Top job platforms (via)
   A job can be on several platforms, so percentages are "% of jobs that
   appear on this platform" and will add up to more than 100.
   ===================================================================== */
SELECT TOP 15
    p.platform,
    COUNT(DISTINCT b.job_key) AS job_count,
    CAST(100.0 * COUNT(DISTINCT b.job_key)
         / (SELECT COUNT(*) FROM gold.fct_job_postings) AS DECIMAL(5,2)) AS pct_of_all_jobs
FROM gold.bridge_job_platforms b
JOIN gold.dim_platform p ON b.platform_key = p.platform_key
GROUP BY p.platform
ORDER BY job_count DESC;


/* =====================================================================
   Q5. Salary: average, min, max (yearly standardized, jobs with salary)
   Uses salary_yearly_std (the standardized column; "salary_standardized"
   was dropped in the Python cleaning).
   ===================================================================== */
-- Q5a. Overall
SELECT
    COUNT(*)                                  AS jobs_with_salary,
    CAST(AVG(salary_yearly_std) AS DECIMAL(12,2)) AS avg_yearly,
    MIN(salary_yearly_std)                    AS min_yearly,
    MAX(salary_yearly_std)                    AS max_yearly
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL;

-- Q5b. Median (more robust than the average)
SELECT DISTINCT
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_yearly_std) OVER () AS median_yearly
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL;

-- Q5c. By seniority level
SELECT
    seniority_level,
    COUNT(*) AS jobs_with_salary,
    CAST(AVG(salary_yearly_std) AS DECIMAL(12,2)) AS avg_yearly,
    MIN(salary_yearly_std) AS min_yearly,
    MAX(salary_yearly_std) AS max_yearly
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL
GROUP BY seniority_level
ORDER BY avg_yearly DESC;

-- Q5d. By schedule type
SELECT
    primary_schedule,
    COUNT(*) AS jobs_with_salary,
    CAST(AVG(salary_yearly_std) AS DECIMAL(12,2)) AS avg_yearly,
    MIN(salary_yearly_std) AS min_yearly,
    MAX(salary_yearly_std) AS max_yearly
FROM gold.fct_job_postings
WHERE salary_yearly_std IS NOT NULL
GROUP BY primary_schedule
ORDER BY avg_yearly DESC;

-- Q5e. Share of jobs that disclose a salary
SELECT
    CAST(100.0 * SUM(CASE WHEN has_salary = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_with_salary
FROM gold.fct_job_postings;


/* =====================================================================
   Q6. Top 15 technical skills
   % is out of ALL jobs (not only jobs that have skills).
   ===================================================================== */
SELECT TOP 15
    k.skill,
    COUNT(DISTINCT b.job_key) AS job_count,
    CAST(100.0 * COUNT(DISTINCT b.job_key)
         / (SELECT COUNT(*) FROM gold.fct_job_postings) AS DECIMAL(5,2)) AS pct_of_all_jobs
FROM gold.bridge_job_skills b
JOIN gold.dim_skill k ON b.skill_key = k.skill_key
GROUP BY k.skill
ORDER BY job_count DESC;

-- Q6b. Average salary for the top skills (jobs with salary only)
SELECT TOP 15
    k.skill,
    COUNT(*) AS jobs_with_salary,
    CAST(AVG(f.salary_yearly_std) AS DECIMAL(12,2)) AS avg_yearly
FROM gold.bridge_job_skills b
JOIN gold.dim_skill k          ON b.skill_key = k.skill_key
JOIN gold.fct_job_postings f   ON b.job_key   = f.job_key
WHERE f.salary_yearly_std IS NOT NULL
GROUP BY k.skill
ORDER BY jobs_with_salary DESC;


/* =====================================================================
   Q7. Top hiring companies
   ===================================================================== */
SELECT TOP 15
    c.company_name,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM gold.fct_job_postings f
JOIN gold.dim_company c ON f.company_key = c.company_key
GROUP BY c.company_name
ORDER BY job_count DESC;


/* =====================================================================
   Q8. How fresh are the postings (posted_at)
   posted_at is TEXT such as '15 hours ago', '3 days ago', '30+ days ago',
   'Not Specified'. It is not in the fact table, so we read silver_jobs.
   ===================================================================== */
WITH p AS (
    SELECT
        job_key,
        posted_at,
        TRY_CAST(CASE WHEN CHARINDEX(' ', posted_at) > 0
                      THEN LEFT(posted_at, CHARINDEX(' ', posted_at) - 1) END AS INT) AS n
    FROM silver.silver_jobs
),
b AS (
    SELECT
        job_key,
        CASE
            WHEN posted_at LIKE '%+%'                          THEN '4. Older than 7 days'
            WHEN n IS NULL                                     THEN '5. Unknown / not specified'
            WHEN posted_at LIKE '%minute%' OR posted_at LIKE '%hour%' THEN '1. Less than 24 hours'
            WHEN posted_at LIKE '%day%' AND n <= 3             THEN '2. 1-3 days'
            WHEN posted_at LIKE '%day%' AND n <= 7             THEN '3. 4-7 days'
            ELSE                                                    '4. Older than 7 days'
        END AS freshness_bucket
    FROM p
)
SELECT
    freshness_bucket,
    COUNT(*) AS job_count,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_jobs
FROM b
GROUP BY freshness_bucket
ORDER BY freshness_bucket;

-- Q8b. Raw values (to check the parsing above)
SELECT TOP 20 posted_at, COUNT(*) AS job_count
FROM silver.silver_jobs
GROUP BY posted_at
ORDER BY job_count DESC;


/* =====================================================================
   BONUS - Trend by month (from dim_date) for the presentation
   ===================================================================== */
SELECT
    d.year, d.month_number, d.month_name,
    COUNT(*) AS job_count
FROM gold.fct_job_postings f
JOIN gold.dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.month_number, d.month_name
ORDER BY d.year, d.month_number;


/* =====================================================================
   RECONCILIATION - numbers to compare with Power BI cards
   ===================================================================== */
SELECT
    (SELECT COUNT(*) FROM gold.fct_job_postings)                                     AS total_jobs,
    (SELECT COUNT(*) FROM gold.dim_company)                                          AS total_companies,
    (SELECT COUNT(*) FROM gold.dim_skill)                                            AS total_skills,
    (SELECT COUNT(*) FROM gold.dim_platform)                                         AS total_platforms,
    (SELECT CAST(AVG(salary_yearly_std) AS DECIMAL(12,2))
       FROM gold.fct_job_postings WHERE salary_yearly_std IS NOT NULL)               AS avg_yearly_salary,
    (SELECT CAST(100.0 * SUM(CASE WHEN is_remote = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))
       FROM gold.fct_job_postings)                                                   AS remote_pct;
