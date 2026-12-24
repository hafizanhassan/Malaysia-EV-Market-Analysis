/* ============================================================================
   02_data_cleaning.sql
   Project: Malaysia EV Market Analysis (2023–2026)
   Purpose: Preview transformation rules and build clean_registrations table.
   ============================================================================ */

-- 1. Preview date casting and year/month extraction
SELECT
    date_reg AS old_text_date,
    CAST(date_reg AS DATE) AS reg_date,
    YEAR(CAST(date_reg AS DATE)) AS reg_year,
    MONTH(CAST(date_reg AS DATE)) AS reg_month
FROM malaysia_cars.raw_registrations
LIMIT 10;

-- 2. Preview fuel category grouping
SELECT 
    fuel AS raw_fuel,
    CASE
        WHEN fuel = 'petrol' THEN 'Petrol'
        WHEN fuel = 'electric' THEN 'Electric (EV)'
        WHEN fuel IN ('diesel', 'greendiesel') THEN 'Diesel'
        WHEN fuel IN ('hybrid_petrol', 'hybrid_diesel') THEN 'Hybrid'
        ELSE 'Other'
    END AS fuel_group,
    COUNT(*) AS total_cars
FROM malaysia_cars.raw_registrations
GROUP BY fuel, fuel_group
ORDER BY total_cars DESC;

-- 3. Preview Malay-to-English vehicle type mapping
SELECT
    type AS raw_type,
    CASE 
        WHEN type = 'motokar' THEN 'Sedan/Hatchback'
        WHEN type = 'jip' THEN 'SUV/4x4'
        WHEN type = 'motokar_pelbagai_utiliti' THEN 'MPV'
        WHEN type = 'pick_up' THEN 'Pickup'
        WHEN type = 'window_van' THEN 'Van'
        ELSE 'Other'
    END AS vehicle_type,
    COUNT(*) AS total_cars
FROM malaysia_cars.raw_registrations
GROUP BY type, vehicle_type
ORDER BY total_cars DESC;

-- 4. Preview registration channel flag ('Rakan Niaga' vs. Physical Office)
SELECT
    state AS reg_state,
    CASE
        WHEN state = 'Rakan Niaga' THEN 'Online Portal'
        ELSE 'Physical Office'
    END AS reg_channel,
    COUNT(*) AS total_cars
FROM malaysia_cars.raw_registrations
GROUP BY state, reg_channel
ORDER BY total_cars DESC;

-- 5. Build cleaned production table
DROP TABLE IF EXISTS malaysia_cars.clean_registrations;

CREATE TABLE malaysia_cars.clean_registrations AS
SELECT
    -- Step 1: Convert VARCHAR date to DATE and extract year/month
    CAST(date_reg AS DATE) AS reg_date,
    YEAR(CAST(date_reg AS DATE)) AS reg_year,
    MONTH(CAST(date_reg AS DATE)) AS reg_month,

    -- Unchanged clean attributes
    maker,
    model,
    colour,

    -- Step 2: Consolidate fuel types
    CASE
        WHEN fuel = 'petrol' THEN 'Petrol'
        WHEN fuel IN ('diesel', 'greendiesel') THEN 'Diesel'
        WHEN fuel IN ('hybrid_petrol', 'hybrid_diesel') THEN 'Hybrid'
        WHEN fuel = 'electric' THEN 'Electric (EV)'
        ELSE 'Other'
    END AS fuel_group,

    -- Step 3: Translate vehicle types to English
    CASE
        WHEN type = 'motokar' THEN 'Sedan/Hatchback'
        WHEN type = 'jip' THEN 'SUV/4x4'
        WHEN type = 'motokar_pelbagai_utiliti' THEN 'MPV'
        WHEN type = 'pick_up' THEN 'Pickup'
        WHEN type = 'window_van' THEN 'Van'
        ELSE 'Other'
    END AS vehicle_type,

    -- Step 4: Flag online portal registrations vs. physical state offices
    CASE
        WHEN state = 'Rakan Niaga' THEN 'Online Portal'
        ELSE 'Physical Office'
    END AS reg_channel,
    state AS reg_state
FROM malaysia_cars.raw_registrations;

-- 6. Verify cleaned table output and row count
SELECT *
FROM malaysia_cars.clean_registrations
LIMIT 10;

SELECT COUNT(*) AS total_clean_rows
FROM malaysia_cars.clean_registrations;
