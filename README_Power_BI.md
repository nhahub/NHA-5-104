# US Data Analyst Job Market Dashboard (Power BI)

An end-to-end Business Intelligence and Data Analytics dashboard built in **Microsoft Power BI** analyzing **58,775 unique Data Analyst job postings** across the United States between **November 2022 and April 2025**.

This project transforms raw job board listings into actionable intelligence across **salary benchmarks, skill demand, remote work adoption, career seniority progression, and seasonal hiring momentum**.

---

## 1. Project Overview & Objectives

The goal of this dashboard is to answer core labor-market questions for job seekers, recruiters, and hiring managers:
* **Market Scale & Geography:** Where are Data Analyst roles concentrated, and how do pay rates vary by state?
* **Work Mode & Hiring Channels:** How prevalent is remote work across contract types, and which job boards drive the highest volume?
* **Compensation Structure:** What is the typical pay for Data Analysts, how do hourly vs. annual rates compare, and how do outliers skew averages?
* **Skills Intelligence:** Which technical tools (`SQL`, `Excel`, `Python`, `BI tools`) are non-negotiable, and how many skills do employers typically request per role?
* **Seniority & Career Levels:** How do job availability, remote flexibility, and salary scale from `Junior / Intern` to `Lead / Manager`?
* **Hiring Trends & Seasonality:** When do hiring peaks occur throughout the calendar year, and how have posting volumes and salaries evolved from 2022 to 2025?

---

## 2. Data Architecture & Modeling

The Power BI semantic model follows a clean **Star Schema** built on curated Gold-layer tables:

* **Fact Table (`gold fct_job_postings`):** Contains job posting grain records including job titles, posting/collection dates, locations (`state`), platforms (`platform`), work mode flags (`Work Mode`), schedule types (`primary_schedule`), seniority tiers (`Seniority`), and disclosed salary figures.
* **Dimension Table (`gold dim_skill`):** Normalized skill attributes linked to job postings to support multi-skill filtering, category breakdowns, and top-skill rankings without duplicating fact-level metrics.

### Core DAX Measures
* **`Total Jobs`:** Distinct count / row count of unique job postings (`58,775` overall).
* **`Median Salary` & `Avg Salary`:** Calculated strictly over **salary-disclosed postings** (`~22%` of total listings) to avoid zero-skew distortion.
* **`Total Skills` & `Max Skills per Job`:** Distinct count of required skills (`DISTINCTCOUNT`) and peak skill density per job requisition.

---

## 3. Design System & Visual Standards

To ensure executive readability and consistency across every report page, the dashboard adheres to a unified visual standard:
* **Consistent Grid & Borders:** All visual containers and slicers use a standardized `1px` teal-blue border with balanced padding and aligned headers.
* **Executive `KEY INSIGHT` Callouts:** Every page features a dark-navy rounded callout box with a gold `KEY INSIGHT` header summarizing the primary takeaway in plain English.
* **Explicit Precision (`Display units = None`):** Data labels on granular charts display exact values rather than abbreviated `K` suffixes where precision matters, paired with descriptive subtitles explaining data caveats (e.g., *disclosed salary roles only* or *last collected date vs. posting date*).
* **Interactive Cross-Filtering:** Standardized left-rail slicers (`State`, `Platform`, `Primary Schedule`, `Seniority`) allow seamless live slicing across pages.

---

## 4. Dashboard Pages Breakdown

1. **Market Overview:** High-level KPIs (`58,775` unique jobs, `$93.5K` median salary), geographic distribution across US states, and core market snapshots.
2. **Work Mode and Sources:** Breakdown of `Remote` (`44.88%`) vs. `Not flagged remote` (`55.12%`), contract schedule mix (`Full-time` `75.69%`, `Contractor` `20.93%`), and top job boards (`LinkedIn`, `BeBee`, `Upwork`).
3. **Salaries & Compensation:** Deep dive into disclosed pay (`$10K` min, `$93.5K` median, `$95.4K` average, `$728K` max), distribution across `Low` (`5,846`), `Mid` (`4,478`), and `High` (`297`) tiers, hourly vs. yearly pay rates, and remote vs. non-remote pay comparisons.
4. **Skills Intelligence:** Demand ranking led by `SQL`, `Excel`, and `Python`, skill category share, skill count per job correlation, and work mode/schedule breakdowns by skill stack.
5. **Seniority & Career Levels:** Career tier distribution (`Senior` `51.29%`, `Lead / Manager` `24.02%`, `Junior / Intern` `13.36%`, `Mid-Level` `11.33%`), pay progression (`~$61K` Junior/Intern up to `~$134K` Lead/Manager), and contract/remote differences by seniority.
6. **Hiring Trends & Channels:** Longitudinal posting volume (`2022–2025`), calendar month seasonality (`January`–`December`), monthly salary trajectory (`~$80K–$110K`), and remote share across top hiring platforms.

---

## 5. Analytical Questions & Data-Backed Answers

### A. Work Mode & Hiring Channels

**Q1. How does remote work availability shift between Full-Time and Contractor roles?**
> **Answer:** While `44.88%` (~`26K`) of all job postings are flagged as remote overall, remote availability varies sharply by contract type. **Full-time roles** represent `75.69%` (~`44K`) of the market and lean predominantly toward non-remote/on-site or hybrid listings (`~30K` non-remote vs. `~15K` remote). In contrast, **Contractor roles** (`20.93%`, ~`12K` jobs) are overwhelmingly remote-friendly, with remote listings outnumbering non-remote contractor roles by roughly **10-to-1**.

**Q2. Which hiring platforms specialize in remote opportunities versus traditional on-site roles?**
> **Answer:** **LinkedIn** leads overall volume (`>20K` postings) with a strong share of traditional corporate roles, followed by **BeBee** and **Upwork**. However, platforms like **Upwork** and **talentify.io** are almost exclusively composed of **remote** listings, whereas enterprise employers and boards like **Walmart** and **Edward Jones** post predominantly non-remote roles.

**Q3. Why does the sum of jobs across platforms exceed the 58,775 unique job count?**
> **Answer:** A single open requisition is frequently cross-posted across multiple job boards simultaneously (e.g., appearing on LinkedIn, BeBee, and ZipRecruiter at the same time). Counting platform appearances measures **channel reach**, whereas the headline KPI (`58,775`) deduplicates postings to reflect **unique job demand**.

---

### B. Salaries & Compensation Structure

**Q4. What explains the upward gap between Average Salary ($95.4K) and Median Salary ($93.5K)?**
> **Answer:** Salary distributions in tech and analytics are right-skewed. While most disclosed positions fall into the **Low** (`5,846` jobs) and **Mid** (`4,478` jobs) tiers, a small group of **High-tier** specialized or leadership roles (`297` jobs, reaching up to `$728K`) pulls the arithmetic mean (`$95.4K`) roughly `$1.9K` above the median (`$93.5K`), making the median a more reliable benchmark for a typical Data Analyst.

**Q5. How does pay rate structure (hourly vs. annual) influence disclosed compensation visuals?**
> **Answer:** Among the `~10K` postings with explicit rate units (`~22%` disclosure rate across the dataset), **hourly pay rates (`an hour`) account for `60.09%` (~`6K`)**, compared to **`39.5%` (~`4K`) listed annually (`a year`)** and `0.41%` monthly. Separating or normalizing hourly rates (typically tied to contractor roles) from annual salaries prevents artificial distortion when comparing Low and Mid salary tiers.

**Q6. Is there a compensation trade-off for Remote Data Analyst positions?**
> **Answer:** Across disclosed salary postings, **Not flagged remote** roles show a slightly higher typical salary bar (hovering near `$100K+`) compared to **Remote** roles (closer to `~$95K`). This gap reflects both regional cost-of-living adjustments in major metro hubs and the high share of hourly/contract listings within the remote segment.

---

### C. Seniority, Career Levels & Skill Mix

**Q7. How steeply does compensation scale from entry-level to leadership roles?**
> **Answer:** Compensation scales consistently with career seniority:
> * **Junior / Intern:** Median `~$55K` (Average `~$61K`)
> * **Mid-Level:** Median `~$95K`
> * **Senior:** Median `~$103K`
> * **Lead / Manager:** Median `~$130K+` (Average `~$134K`)
> 
> Stepping from an entry-level role into a Senior position nearly doubles typical earning potential, with Lead/Manager roles commanding an additional `~25%–30%` leadership premium.

**Q8. Why do Senior roles account for over half (51.3%) of specified career-level postings?**
> **Answer:** Among postings with a specified career tier, **Senior** roles represent `51.29%` (`10.37K` jobs), followed by **Lead / Manager** (`24.02%`, `4.86K`), **Junior / Intern** (`13.36%`, `2.70K`), and **Mid-Level** (`11.33%`, `2.29K`). Employers heavily favor experienced analysts who can own end-to-end pipelines independently—and Senior/Lead tiers also capture the largest absolute volume of remote opportunities.

**Q9. Which technical skills remain core across levels, and how does contract type vary by seniority?**
> **Answer:** **SQL, Excel, and Python** form the universal technical foundation across all seniority tiers, complemented by BI visualization tools (`Power BI`, `Tableau`). Meanwhile, **Full-time** contracts dominate every career level, while **Internships** are concentrated almost exclusively inside the **Junior / Intern** tier.

---

### D. Hiring Trends & Calendar Seasonality

**Q10. What drove the sharp posting peak in 2023 followed by lower volumes in 2024–2025?**
> **Answer:** Monthly collection volume surged in **early-to-mid 2023** (peaking above `3,600` jobs/month in Q1 2023 and sustaining strong volume through Q3 2023) before tapering down across **2024 and early 2025**. This reflects both broader post-2023 tech hiring normalization and the specific scraping/collection window boundaries of the dataset.

**Q11. When is the best time of year for candidates to apply based on calendar seasonality?**
> **Answer:** Aggregating postings by calendar month across all years reveals a clear seasonal cycle:
> * **Peak Hiring Window (Q1):** Job volume is highest in **January** (`>7K` cumulative) through **March** (`>6K`), driven by new annual headcount budgets.
> * **Mid-Year Trough:** Activity steadily cools through spring and hits its lowest point in **August** (`~3K`).
> * **Year-End Rebound (Q4):** Postings climb steadily from September through **December** (`>6K`) as teams rush to fill remaining roles before year-end.

**Q12. Have advertised Data Analyst salaries remained resilient despite lower posting volumes?**
> **Answer:** Yes. Even as monthly posting counts cooled in 2024, both **Median and Average Salary trends** remained resilient within a steady **`~$80K–$110K`** band—even spiking toward `$110K` in early 2025—indicating that while companies hired more selectively, they maintained competitive pay for qualified analytical talent.
