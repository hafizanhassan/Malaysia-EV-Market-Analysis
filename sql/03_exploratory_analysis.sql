/* ============================================================================
   03_exploratory_analysis.sql
   Project: Malaysia EV Market Analysis (2023–2026)
   Purpose: Answer core business questions on growth, fuel share, brands,
            state adoption, and seasonality.
   ============================================================================ */

-- Q1a: Total yearly registrations
SELECT
    reg_year,
    COUNT(*) AS total_registrations
FROM malaysia_cars.clean_registrations
GROUP BY reg_year
ORDER BY reg_year;

-- Q1b: Year-over-Year (YoY) growth %
WITH yearly_totals AS (
    SELECT
        reg_year,
        COUNT(*) AS total_registrations
    FROM malaysia_cars.clean_registrations
    GROUP BY reg_year
)
SELECT
    reg_year,
    total_registrations,
    LAG(total_registrations) OVER (ORDER BY reg_year) AS prev_year_registrations,
    ROUND(
        ((total_registrations - LAG(total_registrations) OVER (ORDER BY reg_year))
        / LAG(total_registrations) OVER (ORDER BY reg_year) * 100.0),
        2
    ) AS yoy_growth_pct
FROM yearly_totals
ORDER BY reg_year;

-- Q2: Yearly registrations and market share % by fuel group
WITH fuel_yearly AS (
    SELECT
        reg_year,
        fuel_group,
        COUNT(*) AS total_cars
    FROM malaysia_cars.clean_registrations
    GROUP BY reg_year, fuel_group
)
SELECT 
    reg_year,
    fuel_group,
    total_cars,
    SUM(total_cars) OVER (PARTITION BY reg_year) AS year_total,
    ROUND(total_cars / SUM(total_cars) OVER (PARTITION BY reg_year) * 100.0, 2) AS market_share_pct
FROM fuel_yearly
ORDER BY reg_year, total_cars DESC;

-- Q3a: Top 10 car brands overall
SELECT 
    maker,
    COUNT(*) AS total_cars,
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM malaysia_cars.clean_registrations) * 100.0, 2) AS market_share_pct
FROM malaysia_cars.clean_registrations
GROUP BY maker
ORDER BY total_cars DESC
LIMIT 10;

-- Q3b: Top 10 Electric Vehicle (EV) brands
SELECT 
    maker,
    COUNT(*) AS total_evs,
    ROUND(
        COUNT(*) / 
        (SELECT COUNT(*) FROM malaysia_cars.clean_registrations WHERE fuel_group = 'Electric (EV)') * 100.0,
        2
    ) AS market_share_pct
FROM malaysia_cars.clean_registrations
WHERE fuel_group = 'Electric (EV)'
GROUP BY maker
ORDER BY total_evs DESC
LIMIT 10;

-- Q4: EV adoption rate by state (Physical Office registrations only)
SELECT 
    reg_state,
    COUNT(*) AS total_cars,
    SUM(CASE WHEN fuel_group = 'Electric (EV)' THEN 1 ELSE 0 END) AS total_evs,
    ROUND(
        SUM(CASE WHEN fuel_group = 'Electric (EV)' THEN 1 ELSE 0 END) / COUNT(*) * 100.0, 
        2
    ) AS ev_adoption_pct
FROM malaysia_cars.clean_registrations
WHERE reg_channel = 'Physical Office'
GROUP BY reg_state
HAVING COUNT(*) >= 100
ORDER BY ev_adoption_pct DESC;

-- Q5: Monthly seasonality (average cars registered per calendar month)
SELECT 
    reg_month,
    COUNT(*) AS total_cars,
    COUNT(DISTINCT reg_year) AS years_counted,
    ROUND(COUNT(*) / COUNT(DISTINCT reg_year), 0) AS avg_monthly_cars
FROM malaysia_cars.clean_registrations
GROUP BY reg_month
ORDER BY reg_month;
