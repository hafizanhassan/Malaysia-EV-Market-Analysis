/* ============================================================================
   04_chart_exports.sql
   Project: Malaysia EV Market Analysis (2023–2026)
   Purpose: Generate aggregated summary tables exported to CSV for Python charts.
   ============================================================================ */

-- Export 1 (chart1_fuel_share.csv): Yearly Fuel & EV Market Share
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
    ROUND(total_cars * 100.0 / SUM(total_cars) OVER (PARTITION BY reg_year), 2) AS market_share_pct
FROM fuel_yearly
ORDER BY reg_year, total_cars DESC;

-- Export 2 (chart2_top_brands.csv): Top 10 Overall vs. Top 10 EV Brands
(
    SELECT 
        'Overall Market' AS segment,
        maker,
        COUNT(*) AS total_cars,
        ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM malaysia_cars.clean_registrations), 2) AS market_share_pct
    FROM malaysia_cars.clean_registrations
    GROUP BY maker
    ORDER BY total_cars DESC
    LIMIT 10
)
UNION ALL
(
    SELECT 
        'EV Market' AS segment,
        maker,
        COUNT(*) AS total_cars,
        ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM malaysia_cars.clean_registrations WHERE fuel_group = 'Electric (EV)'), 2) AS market_share_pct
    FROM malaysia_cars.clean_registrations
    WHERE fuel_group = 'Electric (EV)'
    GROUP BY maker
    ORDER BY total_cars DESC
    LIMIT 10
);

-- Export 3 (chart3_state_ev_adoption.csv): EV Adoption by State
SELECT 
    reg_state,
    COUNT(*) AS total_cars,
    SUM(CASE WHEN fuel_group = 'Electric (EV)' THEN 1 ELSE 0 END) AS total_evs,
    ROUND(SUM(CASE WHEN fuel_group = 'Electric (EV)' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ev_adoption_pct
FROM malaysia_cars.clean_registrations
WHERE reg_channel = 'Physical Office'
GROUP BY reg_state
HAVING COUNT(*) >= 100
ORDER BY ev_adoption_pct DESC;

-- Export 4 (chart4_monthly_seasonality.csv): Peak Registration Months
SELECT 
    reg_month,
    COUNT(*) AS total_cars,
    COUNT(DISTINCT reg_year) AS years_counted,
    ROUND(COUNT(*) / COUNT(DISTINCT reg_year), 0) AS avg_monthly_cars
FROM malaysia_cars.clean_registrations
GROUP BY reg_month
ORDER BY reg_month;

-- End of chart export queries
