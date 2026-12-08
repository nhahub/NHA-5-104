# US Data Analyst Job Market Dashboard (Power BI)

**Dashboard file:** `Job_Market_Analytics.pbix` (open with Power BI Desktop on Windows).

An interactive Business Intelligence dashboard analyzing **58,775 unique Data Analyst job postings** across the United States between **November 2022 and April 2025**. It transforms raw job listings into actionable intelligence across market scale, remote work adoption, compensation benchmarks, skill demand, seniority progression, and seasonal hiring trends.

---

## 1. Data Architecture & Semantic Model
- **Source:** Connects to the `gold` schema of `job_market_db` (SQL Server) in Import mode *(no credentials are stored in this repository)*.
- **Star Schema:**
  - **Fact Table (`gold.fct_job_postings`):** One row per unique job posting containing titles, collection dates, locations, platforms, work mode flags, schedule types, seniority tiers, and disclosed salaries.
  - **Dimension & Bridge Tables:** `dim_company`, `dim_location`, `dim_date`, `dim_platform`, `dim_skill`, `bridge_job_skills`, and `bridge_job_platforms`.
- **Core DAX Measures:** `Total Jobs` (58,775), `Remote %`, `Avg Salary` ($95.4K), `Median Salary` ($93.5K), `Min Salary` ($10K), `Max Salary` ($728K), `Skill Count`, and `Platform Count`.

---

## 2. Dashboard Pages & Visual Standards
Standardized visual layout with consistent borders, executive `KEY INSIGHT` callouts, and synchronized cross-filtering slicers (`State`, `Platform`, `Primary Schedule`, `Seniority`):
1. **Market Overview:** Headline KPIs (58,775 unique jobs, $93.5K median salary), top job titles, geographic distribution by US state, and top hiring companies.
2. **Work Mode & Sources:** Remote (44.88%) vs. Not flagged remote (55.12%), contract schedule mix (Full-time 75.69%, Contractor 20.93%), top job boards (LinkedIn, BeBee, Upwork), and monthly volume.
3. **Salaries & Compensation:** Disclosed pay distribution across Low (5,846), Mid (4,478), and High (297) tiers, hourly (60.09%) vs. annual (39.5%) rate breakdown, and remote vs. non-remote pay comparisons.
4. **Skills Intelligence:** Demand ranking led by **SQL, Excel, and Python**, skill category share, and skill count per job.
5. **Seniority & Career Levels:** Distribution across Senior (51.29%), Lead/Manager (24.02%), Junior/Intern (13.36%), and Mid-Level (11.33%), plus pay scaling (~$61K Junior/Intern avg up to ~$134K Lead/Manager avg).
6. **Hiring Trends & Channels:** Longitudinal posting volume (2022–2025), calendar seasonality (Q1 peak in Jan–Mar, August trough, Q4 rebound), and monthly salary trajectory (~$80K–$110K).

---

## 3. Key Analytical Findings (Q&A Summary)
- **Work Mode by Contract:** Contractor roles are overwhelmingly remote (~10-to-1 remote vs. non-remote), whereas Full-time roles lean more toward on-site/hybrid (~30K non-remote vs. ~15K remote).
- **Platform Reach:** Cross-posting across multiple boards causes total platform appearances to exceed the 58,775 deduplicated job count; LinkedIn leads overall volume while Upwork and talentify.io specialize in remote roles.
- **Salary Skew & Rates:** Right-skewed high-tier roles (up to $728K) pull the average ($95.4K) above the median ($93.5K); hourly listings account for ~60.1% of rate-specified roles.
- **Seniority & Skills:** Stepping from entry-level to Senior nearly doubles median pay (~$55K to ~$103K), with SQL, Excel, and Python serving as core requirements across all tiers.
- **Seasonality:** Hiring peaks in Q1 (Jan–Mar) and rebounds in Q4 (Sep–Dec), while median/average salaries stayed resilient (~$80K–$110K) even as posting counts normalized in 2024–2025.

---

## 4. Data Caveats & Limitations
- Dates reflect when jobs were collected rather than originally posted.
- Only ~22% of postings disclose salary figures; salary visuals reflect disclosed listings only.
- Blank remote flags are categorized as "Not flagged remote".
- Only postings with both city and state (~29%) are plotted on state maps.
