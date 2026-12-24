/* ============================================================================
   01_combine_and_profile.sql
   Project: Malaysia EV Market Analysis (2023–2026)
   Purpose: Combine yearly JPJ registration tables and audit raw data quality.
   ============================================================================ */

-- 1. Combine 2023–2026 tables into a single raw table
DROP TABLE IF EXISTS malaysia_cars.raw_registrations;

CREATE TABLE malaysia_cars.raw_registrations AS
SELECT * FROM malaysia_cars.cars_2023
UNION ALL
SELECT * FROM malaysia_cars.cars_2024
UNION ALL
SELECT * FROM malaysia_cars.cars_2025
UNION ALL
SELECT * FROM malaysia_cars.cars_2026;

-- 2. Verify row counts per year
SELECT
    YEAR(date_reg) AS reg_year,
    COUNT(*) AS total_rows
FROM malaysia_cars.raw_registrations
GROUP BY YEAR(date_reg)
ORDER BY reg_year;

-- 3. Inspect table schema and sample rows
DESCRIBE malaysia_cars.raw_registrations;

SELECT *
FROM malaysia_cars.raw_registrations
LIMIT 10;

-- 4. Count distinct values across categorical columns
SELECT 
    COUNT(DISTINCT type)   AS type_count,   -- 5
    COUNT(DISTINCT maker)  AS maker_count,  -- 133
    COUNT(DISTINCT model)  AS model_count,  -- 833
    COUNT(DISTINCT colour) AS colour_count, -- 16
    COUNT(DISTINCT fuel)   AS fuel_count,   -- 10
    COUNT(DISTINCT state)  AS state_count   -- 17
FROM malaysia_cars.raw_registrations;

-- 5. Inspect category distributions
SELECT type, COUNT(*) AS total
FROM malaysia_cars.raw_registrations
GROUP BY type
ORDER BY total DESC;

SELECT colour, COUNT(*) AS total
FROM malaysia_cars.raw_registrations
GROUP BY colour
ORDER BY total DESC;

SELECT fuel, COUNT(*) AS total
FROM malaysia_cars.raw_registrations
GROUP BY fuel
ORDER BY total DESC;

SELECT state, COUNT(*) AS total
FROM malaysia_cars.raw_registrations
GROUP BY state
ORDER BY total DESC;

-- 6. Audit date range, string length, and missing values
SELECT 
    MIN(date_reg) AS earliest_date,
    MAX(date_reg) AS latest_date,
    SUM(CASE WHEN date_reg IS NULL OR TRIM(date_reg) = '' THEN 1 ELSE 0 END) AS missing_dates,
    MIN(LENGTH(TRIM(date_reg))) AS min_len,
    MAX(LENGTH(TRIM(date_reg))) AS max_len
FROM malaysia_cars.raw_registrations;

-- 7. Audit maker and model whitespace and missing values
SELECT
    COUNT(DISTINCT maker) AS unique_makers,
    COUNT(DISTINCT TRIM(maker)) AS trimmed_unique_makers,
    COUNT(DISTINCT model) AS unique_models,
    COUNT(DISTINCT TRIM(model)) AS trimmed_unique_models,
    SUM(CASE WHEN maker IS NULL OR TRIM(maker) = '' THEN 1 ELSE 0 END) AS missing_makers,
    SUM(CASE WHEN model IS NULL OR TRIM(model) = '' THEN 1 ELSE 0 END) AS missing_models
FROM malaysia_cars.raw_registrations;
