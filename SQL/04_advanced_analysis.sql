-- 1) Layoff Severity Index (event-level + company rollups)
WITH events AS (
  SELECT
    company,
    layoff_date,
    industry,
    country,
    laid_off,
    pct_laid_off,
    -- LSI: weighted sum ( can tweak weights)
    (COALESCE(laid_off,0) / 1000.0) + (COALESCE(pct_laid_off,0) * 5.0) AS lsi
  FROM layoffs_clean_final3
)
-- Top 50 most severe events
SELECT *
FROM events
ORDER BY lsi DESC NULLS LAST
LIMIT 50;
-- Save as: data/outputs/adv_top_events_lsi.csv
