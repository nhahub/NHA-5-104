# Power BI Dashboard: Data Analyst Job Market

**Dashboard file:** `Job_Market_Analytics.pbix` (open with Power BI Desktop on Windows).

## What it shows
An interactive dashboard on 58,775 unique Google job postings for data analysts in the US
(collected Nov 2022 to Apr 2025). It answers the project's 8 business questions: job titles,
locations, remote work and schedule type, platforms, salaries, skills, companies, and timing.

## Data source and model
- Connects to the `gold` schema of the `job_market_db` SQL Server database in Import mode.
- Tables: `fct_job_postings`, `dim_company`, `dim_location`, `dim_date`, `dim_platform`,
  `dim_skill`, `bridge_job_skills`, `bridge_job_platforms`.
- Star schema: one row per job in the fact table, linked to company, location and date.
  Skills and platforms connect through bridge tables because a job can have several of each.
- To refresh the data you need the server address and a login from the team.
  No credentials are stored in this repository.

## Measures (DAX)
Total Jobs, Remote %, Avg Salary, Median Salary, Min Salary, Max Salary, Skill Count, Platform Count.

## Pages
1. **Market Overview:** key numbers, most common job titles, jobs by state, top companies.
2. **Work Mode & Sources:** remote vs not flagged remote, schedule type, platforms, jobs collected per month.
3. **Salaries & Skills:** salary by job title and by state, median, lowest and highest salary, top 15 skills.

The same three filters (state, platform, schedule type) are on every page and stay in sync.

## Limitations
- Dates show when jobs were collected, not when they were posted.
- About 22% of jobs list a salary; salary charts use only those jobs.
- A blank remote value was counted as "not flagged remote".
- Only jobs with a city and state (about 29%) can appear on the state map.

## Screenshots
### Market Overview
![Market Overview]

### Work Mode & Sources
![Work Mode & Sources]

### Salaries & Skills
![Salaries & Skills]
