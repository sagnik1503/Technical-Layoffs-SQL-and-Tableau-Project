DROP TABLE IF EXISTS layoffs_lines;
DROP TABLE IF EXISTS locations_lines;

CREATE TABLE layoffs_lines   (raw_line TEXT);
CREATE TABLE locations_lines (raw_line TEXT);

-- COPY from CSVs as single lines (run these in psql manually after editing paths):
-- \copy layoffs_lines   FROM '/Users/sagnikghosh/Desktop/Global-Layoffs-SQL-Project/data/layoffs.csv'   WITH (FORMAT csv, HEADER true, DELIMITER E'\x01')
-- \copy locations_lines FROM '/Users/sagnikghosh/Desktop/Global-Layoffs-SQL-Project/data/locations.csv' WITH (FORMAT csv, HEADER true, DELIMITER E'\x01')

-- Split semicolon-separated lines into columns
DROP TABLE IF EXISTS layoffs_stage;
CREATE TABLE layoffs_stage AS
SELECT
  (a)[1]  AS c01_nr,
  (a)[2]  AS c02_company,
  (a)[3]  AS c03_location_hq,
  (a)[4]  AS c04_region,
  (a)[5]  AS c05_usstate,
  (a)[6]  AS c06_country,
  (a)[7]  AS c07_continent,
  (a)[8]  AS c08_laid_off,
  (a)[9]  AS c09_date_layoffs,
  (a)[10] AS c10_percentage,
  (a)[11] AS c11_pct_high,
  (a)[12] AS c12_pct_low,
  (a)[13] AS c13_industry,
  (a)[14] AS c14_company_stage,
  (a)[15] AS c15_amount_raised_m,
  (a)[16] AS c16_extra
FROM (
  SELECT regexp_split_to_array(raw_line, ';') AS a
  FROM layoffs_lines
) s;

DROP TABLE IF EXISTS locations_stage;
CREATE TABLE locations_stage AS
SELECT
  (a)[1] AS c01_location_hq,
  (a)[2] AS c02_region,
  (a)[3] AS c03_state,
  (a)[4] AS c04_country,
  (a)[5] AS c05_latitude,
  (a)[6] AS c06_longitude
FROM (
  SELECT regexp_split_to_array(raw_line, ';') AS a
  FROM locations_lines
) s;