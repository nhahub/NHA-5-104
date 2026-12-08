# Key Insights — Job Market Analytics

## Pipeline & Data Architecture
This project consolidates job market data across an end-to-end analytics workflow:
- **Ingestion & Cleaning (`scripts/`):** Data exploration, cleaning, and preparation workflows.
- **Warehouse Modeling (`dbt/`):** Structured transformations across Bronze, Silver, and Gold layers with data tests.
- **Business Analysis (`sql/`):** Analytical SQL queries and output tables (`sql/outputs/`).
- **Interactive Reporting (`powerbi/`):** Multi-view dashboard highlighting market trends, work modes, compensation, and skills.

## Core Business Dimensions
- **Market Demand & Trends:** Tracks overall job volume and monthly movement (`trend_by_month.csv`).
- **In-Demand Roles & Skills:** Identifies top job titles, required technical/soft skills, and work arrangements.
- **Compensation & Geography:** Summarizes salary distributions and key geographic hubs.
- **Data Quality & Reconciliation:** Reflects validation and reconciliation checks across pipeline stages (`RECONCILIATION.csv`).

## Final Verification Notes
- All core team deliverables have been consolidated on the `dev` branch prior to final merge into `main`.
