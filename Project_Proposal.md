# Project Proposal: US Data Analyst Job Market Analytics (Team: NHA-5-S2-104)

## 1. Executive Summary
This project delivers an end-to-end Business Intelligence and Data Engineering solution analyzing **58,775 unique Data Analyst job postings** across the United States between **November 2022 and April 2025**. By transforming raw job board records into a structured Star Schema warehouse and an interactive Power BI dashboard, the project provides actionable insights into compensation benchmarks, in-demand technical skills, remote work adoption, seniority progression, and seasonal hiring patterns.

## 2. Problem Statement & Objectives
Job seekers, recruiters, and workforce planners often lack consolidated, structured market intelligence on how analytical roles and pay vary across regions, contract types, and experience levels. This project aims to:
- Quantify market volume, monthly trends, and geographic concentration across US states.
- Compare remote vs. non-remote availability across Full-Time and Contractor roles, as well as hiring channels.
- Evaluate salary distributions (median vs. average), pay rate units (hourly vs. annual), and seniority pay progression.
- Identify core technical and analytical skills (led by **SQL**, **Excel**, and **Python**) and how skill requirements scale across career levels.

## 3. Data Architecture & Tech Stack
- **Ingestion, Exploration & Cleaning (`scripts/`):** Python workflows for profiling, deduplication, and data preparation.
- **Data Warehouse (`dbt/`):** `jobmarket_dbt` implementing Medallion layers (**Bronze, Silver, Gold**) and a Star Schema (`gold.fct_job_postings`, dimension tables, and bridge tables) backed by data tests.
- **SQL Analytics (`sql/`):** Analytical SQL scripts (`business_questions.sql`) and exported result datasets in `sql/outputs/` (including reconciliation and monthly trends).
- **Interactive BI (`powerbi/`):** Multi-page Power BI dashboard (`Job_Market_Analytics.pbix`) with cross-filtering slicers and executive key-insight callouts.
- **Documentation (`docs/`):** Consolidated analytical findings (`docs/key_insights.md`), project documentation, and presentation materials.

## 4. Key Analytical Findings (Preliminary / Consolidated)
- **Scale & Compensation:** 58,775 unique postings with a median salary of **$93.5K** and an average salary of **$95.4K** across salary-disclosed roles.
- **Work Mode & Schedule:** **44.88%** remote vs. **55.12%** non-remote/unflagged; Full-Time represents **75.69%** and Contractor represents **20.93%**.
- **Seniority & Pay Scaling:** Senior roles account for **51.29%** of level-specified postings, with median compensation rising from **~$55K** (Junior/Intern) to **~$130K+** (Lead/Manager).
- **Seasonality:** Hiring activity peaks in Q1 (Jan–Mar) and rebounds in Q4 (Sep–Dec), while salary bands remain resilient (~$80K–$110K) across 2024–2025.

## 5. Data Caveats & Limitations
- Dates reflect data collection timestamps rather than original job posting dates.
- Approximately **22%** of postings disclose salary information; salary metrics apply to disclosed postings only.
- Blank remote indicators are treated as not flagged remote.
- State-level map coverage applies to records with city and state details (~29%).

## 6. Team Roles & Delivery Plan
- **Shehab Talaat:** Data exploration and cleaning (`scripts/`).
- **Haneen Mohamed:** dbt modeling, Star Schema warehouse, and tests (`dbt/`).
- **Jowairia Kassem:** SQL business analysis and output exports (`sql/`).
- **Shaza:** Power BI semantic model, DAX measures, and interactive report (`powerbi/`).
- **Momen Salem:** Project coordination, QA, documentation (`docs/` & `README.md`), and release integration.
