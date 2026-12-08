# Data Analyst Job Market DBT Pipeline

An end-to-end analytics pipeline built on ~61.7K Google Jobs postings for "data analyst" roles in the US.
Python cleans and engineers features, the data is loaded into **SQL Server**, **dbt** models it through
`raw → silver → gold` layers into a **star schema**, and **Power BI** sits on top of the gold layer.

> **Goal:** understand what the data analyst job market asks for: top skills, salaries, remote share,
> seniority, and who is hiring.

---

## Architecture

```mermaid
flowchart LR
    A["Raw CSV<br/>Google Jobs postings"] --> B["Python<br/>cleaning + feature engineering"]
    B --> C[("Parquet file<br/>cleaned data")]
    C --> D["Python loader<br/>load_raw.py"]
    D --> E[("SQL Server<br/>raw.job_market")]
    E --> F["dbt silver<br/>one clean row per job"]
    F --> G["dbt gold<br/>star schema"]
```

| Layer | Schema | Built by | What it holds |
|---|---|---|---|
| **raw** | `raw` | Python (`scripts/load_raw.py`) | The cleaned parquet loaded as is, one row per scraped row |
| **silver** | `silver` | dbt | One clean row per job, skills and sites opened into rows |
| **gold** | `gold` | dbt | Star schema: dimensions, fact and bridge tables |

## Tech stack

Python (pandas, pyarrow, SQLAlchemy, pyodbc) · SQL Server · dbt (dbt-sqlserver) · Power BI

---

## Data

- **Source:** Google Jobs search results for "data analyst" (United States)._
- **Size after cleaning:** 61,732 rows, 30 columns.
- The raw file is **not included** in this repo because of its size (see `.gitignore`).

### Python cleaning and feature engineering (before loading)

- Dropped empty or useless columns, removed same-job-same-day duplicates, and trimmed/standardized text.
- Filled missing values (`work_from_home`, `location`, `via`, `posted_at`).
- Split job type into `primary_schedule` and `schedule_list`.
- Built `skills_list` from `description_tokens`, with a fallback that searches the job description.
- Standardized salary to yearly / monthly / weekly / hourly, including salaries found in the description.
- Added features: `seniority_level`, `salary_tier`, `has_salary`, `skills_count` and date parts.

### Loading (`scripts/load_raw.py`)

The parquet is loaded into `raw.job_market` as is. Only technical changes are made:
list columns become JSON text, a `row_id` is added, and the large `description` column is skipped
(not needed downstream; use `--with-description` to load it).

---

## dbt models

```
models/
├── sources.yml
├── silver/
│   ├── silver_jobs.sql            one row per job (latest scrape kept)
│   ├── silver_job_skills.sql      one row per (job, skill)  – opens the JSON list with OPENJSON
│   ├── silver_job_platforms.sql   one row per (job, site it was posted on)
│   └── schema.yml
└── gold/
    ├── dim_company.sql
    ├── dim_location.sql           city / state / location type
    ├── dim_platform.sql
    ├── dim_date.sql
    ├── dim_skill.sql
    ├── fct_job_postings.sql       one row per job
    ├── bridge_job_skills.sql      job ↔ skill   (many-to-many)
    ├── bridge_job_platforms.sql   job ↔ site    (many-to-many)
    └── schema.yml
```

### Star schema

```mermaid
erDiagram
    fct_job_postings }o--|| dim_company : company_key
    fct_job_postings }o--|| dim_location : location_key
    fct_job_postings }o--|| dim_date : date_key
    fct_job_postings ||--o{ bridge_job_skills : job_key
    bridge_job_skills }o--|| dim_skill : skill_key
    fct_job_postings ||--o{ bridge_job_platforms : job_key
    bridge_job_platforms }o--|| dim_platform : platform_key
```

### Design decisions

- **De-duplication:** the same job can be scraped on several days. `silver_jobs` keeps one row per job
  (the latest scrape; change `desc` to `asc` in the model to keep the first appearance).
- **Skills and sites are bridge tables:** a job has many skills and can be posted on several sites,
  so each is modeled as many-to-many instead of repeating the job.
- **Surrogate job key:** `job_id` is very long (up to ~1,900 characters) and repeats across days,
  so an MD5 `job_key` is used for joins.

### Data quality

`dbt test` runs **38 tests** (unique / not null on keys, and relationships between facts, dimensions and bridges).

---

## How to run

**Requirements:** Python 3.12, SQL Server, ODBC Driver 18 for SQL Server.

```bash
# 1. environment
python -m venv .venv-dbt
.venv-dbt\Scripts\activate          # Windows
pip install -r requirements.txt

# 2. credentials, as environment variables (never commit them)
#    server_address_dbt   (IP or host, without the port)
#    server_user_name_dbt
#    server_password_dbt

# 3. put the cleaned file at data/job_market_cleaned_fe.parquet, then load it
python scripts/load_raw.py --dry-run     # check first, no database
python scripts/load_raw.py

# 4. build and test the models
cd jobmarket_dbt
dbt debug
dbt run
dbt test
```

`profiles.yml` lives outside the repo (`~/.dbt/profiles.yml`) and reads the credentials from the same
environment variables:

```yaml
jobmarket_dbt:
  target: dev
  outputs:
    dev:
      type: sqlserver
      driver: 'ODBC Driver 18 for SQL Server'
      server: "{{ env_var('server_address_dbt') }}"
      port: 1433
      database: job_market_db
      schema: dev
      user: "{{ env_var('server_user_name_dbt') }}"
      password: "{{ env_var('server_password_dbt') }}"
      encrypt: true
      trust_cert: true
      threads: 4
```

## Project structure

```
├── scripts/
│   └── load_raw.py              parquet → raw.job_market
├── jobmarket_dbt/               dbt project (silver + gold)
├── requirements.txt
└── README.md
```
