# Job Market Data Exploration, Cleaning & Source Documentation (`scripts/`)

This directory contains the data exploration and cleaning workflow, source and sample documentation, and supporting files for the **Job Market Analysis** project (`Data Analyst Job Postings [Pay, Skills, Benefits]`).

---

## 📁 Contents in `scripts/`

* `Exploring&Cleaning.ipynb` — End-to-end exploratory data analysis (EDA), data cleaning pipeline, salary standardization, skill extraction, and feature engineering workflow.
* `data_cleaning_report.pdf` / `data_cleaning_report_en.pdf` — Documentation covering the cleaning stages, key findings/recommendations, and engineered features.
* `data_source_documentation.pdf` / `data_source_documentation_en.pdf` — Documentation of the primary Kaggle dataset (`gsearch_jobs.csv`) and the sample dataset (`output.csv`).
* `output.csv` — Sample dataset (`1,000` rows, `27` columns) used for inspection and validation.

> **Note:** The full raw dataset (`gsearch_jobs.csv`, ~290 MB) is not committed to Git due to file size limits and repository ignore rules.

---

## 📊 Data Source & Sample Overview

* **Source Dataset:** *Data Analyst Job Postings [Pay, Skills, Benefits]* (`gsearch_jobs.csv`) on Kaggle  
  `https://www.kaggle.com/datasets/lukebarousse/data-analyst-job-postings-google-search?select=gsearch_jobs.csv`
* **Sample (`output.csv`):**
  * **Shape:** `1,000` records × `27` columns (`960` unique `job_id` values)
  * **Collection Window (`date_time`):** `2023-08-02` to `2025-04-18`
  * **Search Scope:** `search_term = "data analyst"`, `search_location = "United States"`
  * **Salary Coverage:** `92` non-null standardized salary records (`9.20%` of the sample; mean `~$96,838`, median `~$92,040`)

---

## 🧹 Pipeline & Feature Engineering Summary

1. **Data Exploration & Deduplication:** Inspected schema, missing values, and duplicate `job_id` records before removing exact same-ID / same-date duplicates.
2. **Text, Date & Categorical Standardization:** Normalized text whitespace and missing values, parsed timestamps/dates, and standardized categorical fields.
3. **Salary Standardization & Skill Extraction:** Normalized compensation rates and extracted technical skills from tokenized/raw job descriptions.
4. **Feature Engineering:** Added engineered attributes including:
   * `seniority_level` : Extracted from `title` into `Intern`, `Junior`, `Senior / Lead`, `Management / Executive`, or `Mid / Unspecified`.
   * `post_year` : Extracted the posting year from the posting date/timestamp to support yearly trend tracking.
   * `post_month` : Extracted the numeric posting month to support monthly aggregations and chronological sorting.
   * `post_month_name` : Extracted the posting month name to make time-series charts and reports easier to read.
   * `post_day_name` : Extracted the day of the week from the posting date to analyze posting activity across days.
   * `post_Quarter` : Extracted the calendar quarter from the posting date to track quarterly hiring patterns.
   * `skills_count` : Computed the count of standardized technical skills per job posting from `skills_list`.
   * `salary_tier` : Categorized salary records by disclosure and pay structure (`Disclosed`, `Estimated / Rate-Based`, or `Not Disclosed`).
   * `work_mode` : Synthesized `work_from_home`, `location`, and `description` cues into `Remote`, `Hybrid`, or `On-site / Unspecified`.
   * `salary_band` : Grouped standardized compensation into salary tiers (`< $60k`, `$60k - $90k`, `$90k - $120k`, `$120k - $160k`, `$160k+`, or `Not Disclosed`).

---

## 🚀 How to Run

1. Open `Exploring&Cleaning.ipynb` in **Jupyter Notebook**, **Google Colab**, or **VS Code**.
2. Ensure ( `gsearch_jobs.csv`) is accessible in the working directory.
3. Run the cells sequentially to reproduce the cleaning report, engineered columns, and downstream analytical tables.
