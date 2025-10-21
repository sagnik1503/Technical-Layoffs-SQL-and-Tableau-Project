# Global Tech Layoffs (2020–2025) — SQL → Insights → Tableau

**Author:** Sagnik Ghosh (Melbourne)  
**Goal:** Build an end-to-end analytics pipeline using PostgreSQL to preprocess a Kaggle dataset on global technology sector layoffs, generate business key performance indicators, and present findings through an executive-level Tableau dashboard.

---

## 🔎 Business Questions
- What were the global trends in the technology sector layoffs from 2020 to 2025?
- Which **industries** and **countries** accounted for the largest workforce reductions?
- Is there a correlation between higher funding levels and the magnitude of layoffs conducted by companies?
- Which companies look **resilient** (high funding, consistently low layoff %)?

---

## 🧰 Tech Stack
- **PostgreSQL** (data cleaning, modelling, KPIs)
- **pgAdmin 4** (querying & CSV exports)
- **Tableau Public** (dashboard)
- **Git + GitHub** (version control & portfolio)

---

## 📂 Repository Structure
Global-Layoffs-SQL-Project/
├── data/
│ ├── layoffs.csv # original Kaggle file(s)
│ ├── locations.csv # location lookup
│ └── outputs/ # exported results (CSV)
├── images/
│ └── dashboard_preview.png # Tableau screenshot(s)
├── sql/
│ ├── 01_create_tables.sql # raw → staged tables
│ ├── 02_data_cleaning.sql # typed, cleaned model (layoffs_clean_final3)
│ ├── 03_kpis.sql # core KPIs (year, industry, country, trend)
│ └── 04_advanced_analysis.sql # severity index, funding, resilience, etc.
└── README.md

---

## 🗃️ Data
- **Source:** Kaggle – *Tech Layoffs 2020–2024/25* (semicolon-separated; inconsistent formats).
- **Final clean table:** `layoffs_clean_final3` (2,078 rows; 2020-03-12 → 2025-09-23).  
  Key fields: `company, industry, country, continent, layoff_date, laid_off, pct_laid_off, funds_raised_m`.

---

## 🧼 Data Quality Audit
A column-level data quality audit was conducted (refer to data/outputs/data_quality_summary.csv):
- **Complete:** `layoff_date`, `laid_off`
- **Gaps:** `industry`, `funds_raised_m`, `pct_laid_off` (10–20% missing for some fields)
-Data handling included the use of COALESCE('unknown') for categorical variables and aggregation methods that exclude null values.

It should be noted that public layoff disclosures frequently omit total workforce or funding amounts. The audit quantifies these data gaps prior to analysis.

---

## 📈 KPIs & Advanced Analysis (CSV outputs in `/data/outputs/`)
**Core KPIs**
- `kpi_laid_off_by_year.csv`
- `kpi_laid_off_by_industry.csv`
- `kpi_laid_off_by_country.csv`
- `kpi_top_companies_by_laid_off.csv`
- `kpi_monthly_trend_rolling.csv` (plus 3-month rolling)

**Advanced**
- `adv_top_events_lsi.csv` (Layoff Severity Index)
- `adv_company_severity.csv`
- `adv_year_by_industry.csv`
- `adv_industry_share_by_year.csv`
- `adv_funding_quintiles_vs_layoffs.csv`
- `adv_continent_monthly_rolling.csv`
- `adv_country_last12m.csv`
- `adv_resilient_companies.csv` (≥$100M raised, ≤10% layoff)

---

## 🧠 Findings (high level)
-Global layoffs exhibited **distinct increases** after 2022. The three-month rolling average highlights a significant spike in 2023.
The **cloud, consumer, finance, and transportation sectors** were among those most affected in terms of total headcount reductions.
- **Funding vs Layoffs:** higher funding tiers correlate with larger event sizes (see funding quintiles analysis).
- A small set of **resilient firms** raised substantial capital yet kept layoff % ≤ 10%.



## 📊 Dashboard
![Dashboard preview](images/dashboard_preview.png)

- Built in **Tableau Public** from the exported CSVs.
- Sections: Global trend, Industry & Country leaders, Funding vs Layoff scale, Resilient companies, Industry share by year.

> If published, add your live link here:
> **Live dashboard:** _https://public.tableau.com/views/GlobalTechLayoffs20202025SQLtoInsights/Dashboard1?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link

---

## ▶️ Reproduce Locally (quick start)
1. Create a database `layoffs_project` in PostgreSQL.
2. Run `sql/01_create_tables.sql` to create raw line tables & staged splits.  
   - Import with `\copy` (1-column load using `DELIMITER E'\x01'` to preserve semicolons).
3. Run `sql/02_data_cleaning.sql` → builds `layoffs_clean_final3`.
4. Run `sql/03_kpis.sql` and `sql/04_advanced_analysis.sql`.  
   Export each result to `data/outputs/` via pgAdmin (“Save results to file”).
5. Open the CSVs in **Tableau** to recreate the dashboard.

---

## 📬 Contact
Sagnik Kumar Ghosh  
LinkedIn: https://www.linkedin.com/in/sagnik--ghosh/