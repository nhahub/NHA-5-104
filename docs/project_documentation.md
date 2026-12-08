# US Data Analyst Job Market Analysis — Project Documentation

## 1. Project Overview
This project analyzes **58,775 unique Google job postings** for Data Analyst and related analytics roles across the United States from **November 2022 to April 2025**. The goal is to uncover hiring demand, compensation benchmarks, remote and contract work dynamics, required technical skills, career seniority progression, and seasonal hiring patterns.

- **Repository:** `momensalem4-ctrl/NHA-5-104`
- **Core Stack:** Python, dbt, Microsoft SQL Server, Power BI Desktop, DAX Studio

---

## 2. Data Scope & Key Caveats
- **Time Window:** November 2022 – April 2025 (`58,775` unique job postings).
- **Salary Disclosure:** Roughly **13,000 postings (~22%)** include disclosed compensation figures (`Min: $10,000`, `Median: $93,500`, `Average: $95,393`, `Max: $728,000`).
- **Collection Dates:** Monthly trends reflect when postings were last collected/scraped rather than initial publication dates.
- **Multi-Platform Listings:** Individual roles may appear across multiple job boards, so platform counts exceed `58,775`.

---

## 3. Data Architecture
The project follows a layered data engineering and analytics workflow:
1. **Data Ingestion & Transformation:** Raw job postings processed and structured using Python and SQL/dbt across **Bronze, Silver, and Gold** / dimensional layers.
2. **Semantic Modeling & BI:** Interactive **Power BI** reporting built with DAX measures, slicers, and dedicated analytical views:
   - *Market Overview*
   - *Work Mode and Sources*
   - *Salaries & Compensation*
   - *Seniority & Career Levels*
   - *Skills Intelligence*
   - *Hiring Trends & Channels*

---

## 4. Key Analytical Findings

### Market Scale, Titles & Channels
- **Top Job Titles:** *Data Analyst* leads with **6,446 jobs (~11%)**, followed by *Senior Data Analyst* (**1,719 jobs**), reflecting broad title fragmentation across postings.
- **Top Channels:** *LinkedIn* leads overall platform volume, while *Upwork* leads contract/freelance postings with **7,526 jobs**.

### Work Mode & Contract Structure
- **Remote Share:** **44.88% (~26K jobs)** are flagged as remote vs. **55.12% (~32K jobs)** not flagged as remote.
- **Schedule Mix:** **Full-time** accounts for **75.69% (~44K jobs)**, **Contractor** represents **20.93% (~12K jobs)**, and **3.38%** covers part-time, internships, and other schedules. Contractor roles lean heavily remote (~10:1 remote vs. non-remote), whereas full-time roles lean more toward on-site/hybrid (~30K vs. ~15K).

### Compensation Benchmarks
- **Central Tendency & Skew:** Median salary is **$93,500** vs. an average of **$95,393** among salary-disclosed roles, pulled slightly upward by specialized and leadership roles.
- **Salary Tiers & Pay Rates:** Disclosed jobs cluster in **Low (5,846)** and **Mid (4,478)** tiers compared to **High (297)**, with **60.09%** listed as hourly rates vs. **39.50%** annual.

### Technical Skills Intelligence
- **Skills Catalog:** **134 total skills** tracked, with up to **25 skills** listed in a single job posting.
- **Core Demand:** **SQL (~30K postings)**, **Excel (~19K)**, and **Python (~16K)** lead demand—forming the core foundation across over 70% of listings—followed by **Tableau (~15K)** and **Power BI (~14K)**.

### Seniority & Career Progression
- **Seniority Share:** **Senior (51.29%, 10.37K)** leads demand, followed by **Lead / Manager (24.02%, 4.86K)**, **Junior / Intern (13.36%, 2.70K)**, and **Mid-Level (11.33%, 2.29K)**.
- **Pay Progression:** Median compensation rises steadily from **~$55K** (Junior/Intern) and **~$95K** (Mid-Level) to **~$103K** (Senior) and **~$130K+** (Lead/Manager).

### Hiring Trends & Seasonality
- **Multi-Year Trend:** Posting volume peaked in **2023 (>3,600/month)** before moderating and stabilizing across **2024–2025**.
- **Annual Seasonality:** Hiring peaks in **Q1** (Jan `>7K`, Mar `>6K`), dips around **August (~3K)**, and rebounds toward year-end (**Q4 >6K**), while disclosed salaries remain resilient within the **$80K–$110K** band.

---

## 5. Repository Structure
- `README.md` — Project summary, setup, and overview.
- `Project Proposal.md` — Project scope, objectives, and plan.
- `Job_Market_Presentation.pdf` — Project slide deck.
- `US_Data_Analyst_Infographic_AR.jpg` — Visual summary infographic.
- `docs/project_documentation.md` — Consolidated project documentation.
