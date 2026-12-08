# US Data Analyst Job Market Analytics (Team: NHA-5-S2-104)

An end-to-end Business Intelligence and Data Engineering project analyzing **58,775 unique Data Analyst job postings** across the United States (**November 2022 – April 2025**). The pipeline transforms raw job listings into a Star Schema data warehouse and interactive Power BI analytics covering compensation benchmarks, remote work adoption, skill demand, career seniority, and seasonal hiring trends.

---

## Key Project Highlights
- **Dataset Scale:** 58,775 deduplicated US Data Analyst job postings (Nov 2022 – Apr 2025).
- **Compensation Benchmarks:** Median salary of **$93.5K** and average salary of **$95.4K** across disclosed listings (~22% disclosure rate).
- **Work Mode & Contracts:** **44.88%** remote vs. **55.12%** non-remote/unflagged; Full-time roles account for **75.69%** and Contractor roles for **20.93%**.
- **Top Core Skills:** **SQL**, **Excel**, and **Python** lead technical requirements across all seniority tiers.
- **Career Progression:** Senior roles represent **51.29%** of level-specified postings, with median pay scaling from **~$55K** (Junior/Intern) to **~$130K+** (Lead/Manager).

---

## Pipeline Architecture (Medallion: Bronze / Silver / Gold)
1. **Data Exploration & Cleaning (`scripts/`):** Python notebooks and pipeline documentation for initial ingestion, exploration, and cleaning.
2. **Data Warehouse Modeling (`dbt/`):** `jobmarket_dbt` project transforming data across **Bronze, Silver, and Gold** layers into a Star Schema (`gold.fct_job_postings`, dimensions, and bridge tables) with automated dbt tests.
3. **SQL Business Analysis (`sql/`):** Analytical SQL queries (`business_questions.sql`) and exported validation/analysis tables (`sql/outputs/`).
4. **Interactive Dashboard (`powerbi/`):** 6-page Power BI report (`Job_Market_Analytics.pbix`) with synchronized slicers and executive key-insight callouts.
5. **Documentation (`docs/` & `data/`):** Consolidated findings (`docs/key_insights.md`), project proposal, presentation, and data source documentation.

---

## Repository Structure
- `scripts/` — Data exploration & cleaning notebook (`Exploring&Cleaning.ipynb`), pipeline PDF, and `README.md`.
- `dbt/` — `jobmarket_dbt` warehouse models, `db_connection.sql`, `requirements.txt`, helper scripts, and `README.md`.
- `sql/` — `business_questions.sql` and `outputs/` (`RECONCILIATION.csv`, `Results.csv`, `WhatExistsResults.csv`, `business_questions.csv`, `trend_by_month.csv`).
- `powerbi/` — `Job_Market_Analytics.pbix`, dashboard view exports, and detailed `README.md`.
- `docs/` — `key_insights.md` and project documentation.
- `data/` — Folder structure (`raw/`, `processed/`) and `Data Source & Sample Documentation .pdf`.

---

## Team & Contributions
- **Data Exploration & Cleaning (`scripts/`):** Shehab Talaat
- **dbt Modeling & Warehouse (`dbt/`):** Haneen Mohamed
- **SQL Business Analysis & Outputs (`sql/`):** Jowairia Kassem
- **Power BI Visualization (`powerbi/`):** Shaza
- **Project Coordination, QA, Documentation & Release:** Momen Salem

---

## Quick Execution Guide
1. **Environment Setup:** Configure SQL Server credentials (`DB_SERVER`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`) and install dependencies from `dbt/requirements.txt`.
2. **Warehouse Build:** Load raw data and execute `dbt run` and `dbt test` inside `dbt/jobmarket_dbt`.
3. **Analysis & Validation:** Review query outputs in `sql/outputs/` and key findings in `docs/key_insights.md`.
4. **Visualization:** Open `powerbi/Job_Market_Analytics.pbix` in Power BI Desktop to explore the interactive pages.
