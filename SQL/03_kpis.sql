SELECT
  EXTRACT(YEAR FROM layoff_date)::int AS year,
  SUM(laid_off) AS total_laid_off
FROM layoffs_clean_final3
WHERE layoff_date IS NOT NULL
GROUP BY 1
ORDER BY 1;

SELECT
  COALESCE(industry,'unknown') AS industry,
  SUM(laid_off) AS total_laid_off
FROM layoffs_clean_final3
GROUP BY 1
ORDER BY total_laid_off DESC
LIMIT 15;

SELECT
  COALESCE(country,'unknown') AS country,
  SUM(laid_off) AS total_laid_off
FROM layoffs_clean_final3
GROUP BY 1
ORDER BY total_laid_off DESC
LIMIT 15;

SELECT company,
       SUM(laid_off) AS total_laid_off,
       COUNT(*)      AS events
FROM layoffs_clean_final3
GROUP BY company
HAVING SUM(laid_off) IS NOT NULL
ORDER BY total_laid_off DESC
LIMIT 20;

WITH monthly AS (
  SELECT date_trunc('month', layoff_date)::date AS month_start,
         SUM(laid_off) AS laid_off_month
  FROM layoffs_clean_final3
  WHERE layoff_date IS NOT NULL
  GROUP BY 1
)
SELECT month_start,
       laid_off_month,
       SUM(laid_off_month) OVER (
         ORDER BY month_start
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ) AS laid_off_rolling_3m
FROM monthly
ORDER BY month_start;


WITH base AS (
  SELECT
    COUNT(*)::numeric AS total_rows
  FROM layoffs_clean_final3
),
metrics AS (
  SELECT
    'company'        AS column_name,
    COUNT(*) FILTER (WHERE company IS NULL)             AS null_count,
    COUNT(DISTINCT company)                             AS distinct_values
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'location_hq',
    COUNT(*) FILTER (WHERE location_hq IS NULL),
    COUNT(DISTINCT location_hq)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'region',
    COUNT(*) FILTER (WHERE region IS NULL),
    COUNT(DISTINCT region)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'country',
    COUNT(*) FILTER (WHERE country IS NULL),
    COUNT(DISTINCT country)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'continent',
    COUNT(*) FILTER (WHERE continent IS NULL),
    COUNT(DISTINCT continent)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'industry',
    COUNT(*) FILTER (WHERE industry IS NULL),
    COUNT(DISTINCT industry)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'company_stage',
    COUNT(*) FILTER (WHERE company_stage IS NULL),
    COUNT(DISTINCT company_stage)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'laid_off',
    COUNT(*) FILTER (WHERE laid_off IS NULL),
    COUNT(DISTINCT laid_off)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'pct_laid_off',
    COUNT(*) FILTER (WHERE pct_laid_off IS NULL),
    COUNT(DISTINCT pct_laid_off)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'funds_raised_m',
    COUNT(*) FILTER (WHERE funds_raised_m IS NULL),
    COUNT(DISTINCT funds_raised_m)
  FROM layoffs_clean_final3
  UNION ALL
  SELECT
    'layoff_date',
    COUNT(*) FILTER (WHERE layoff_date IS NULL),
    COUNT(DISTINCT layoff_date)
  FROM layoffs_clean_final3
)
SELECT
  m.column_name,
  ROUND(m.null_count / b.total_rows * 100, 2) AS null_pct,
  m.distinct_values,
  CASE
    WHEN m.null_count > 0 THEN 'Missing values present'
    ELSE 'Complete'
  END AS quality_flag
FROM metrics m, base b
ORDER BY null_pct DESC;
