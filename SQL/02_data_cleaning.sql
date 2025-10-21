DROP TABLE IF EXISTS layoffs_clean_final3;

CREATE TABLE layoffs_clean_final3 AS
WITH src AS (
  SELECT
    c02_company                        AS company,
    NULLIF(TRIM(c03_location_hq),'')   AS location_hq,
    NULLIF(TRIM(c04_region),'')        AS region,
    NULLIF(TRIM(c05_usstate),'')       AS us_state,
    NULLIF(TRIM(c06_country),'')       AS country,
    NULLIF(TRIM(c07_continent),'')     AS continent,
    TRIM(c08_laid_off)                 AS laid_off_txt,
    TRIM(c09_date_layoffs)             AS raw_date,
    TRIM(REPLACE(c10_percentage,' ','')) AS raw_pct,
    NULLIF(TRIM(c13_industry),'')      AS industry,
    NULLIF(TRIM(c14_company_stage),'') AS company_stage,
    TRIM(c15_amount_raised_m)          AS funds_raised_txt
  FROM layoffs_stage
),
typed AS (
  SELECT
    company, location_hq, region, us_state, country, continent,
    industry, company_stage, raw_date,
    CASE WHEN laid_off_txt ~ '^[0-9]+$' THEN laid_off_txt::INT END AS laid_off,
    CASE
      WHEN raw_pct ~ '^[0-9]+(\.[0-9]+)?%?$' THEN
        CASE WHEN REPLACE(raw_pct,'%','')::NUMERIC > 1
             THEN REPLACE(raw_pct,'%','')::NUMERIC/100.0
             ELSE REPLACE(raw_pct,'%','')::NUMERIC
        END
    END AS pct_laid_off,
    CASE WHEN funds_raised_txt ~ '^[0-9]+(\.[0-9]+)?$'
         THEN funds_raised_txt::NUMERIC END AS funds_raised_m
  FROM src
),
norm AS (
  SELECT *,
         regexp_replace(raw_date, '[./]', '-', 'g') AS rd
  FROM typed
),
dated AS (
  SELECT
    company, location_hq, region, us_state, country, continent,
    industry, company_stage, laid_off, pct_laid_off, funds_raised_m, raw_date,
    CASE
      WHEN rd ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN make_date(split_part(rd,'-',1)::int,
                       split_part(rd,'-',2)::int,
                       split_part(rd,'-',3)::int)
      WHEN rd ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
        THEN make_date(split_part(rd,'-',3)::int,
                       split_part(rd,'-',2)::int,
                       split_part(rd,'-',1)::int)
      -- dd-mm-yy → always 2000 + yy (so 20 → 2020, 25 → 2025)
      WHEN rd ~ '^[0-9]{2}-[0-9]{2}-[0-9]{2}$'
        THEN make_date(2000 + split_part(rd,'-',3)::int,
                       split_part(rd,'-',2)::int,
                       split_part(rd,'-',1)::int)
      ELSE NULL
    END AS layoff_date
  FROM norm
)
SELECT
  company, location_hq, region, us_state, country, continent,
  laid_off, layoff_date, pct_laid_off, industry, company_stage, funds_raised_m
FROM dated;