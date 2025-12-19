-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: create_views.sql
-- Description: This script creates three views for the database.
--              Each view contains JOINs and WHERE clauses as per requirements.
--              Views are useful for common queries and data analysis.
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- View 1: vw_weather_by_state
-- ============================================================================
-- Description: This view displays weather observations with location details
--              filtered for specific states. It joins fact_weather_observations
--              with dim_location and dim_date tables.
-- 
-- Usefulness: 
--   - Useful for analyzing weather patterns by state
--   - Provides easy access to weather data with location context
--   - Helps identify weather trends across different geographic regions
--   - Simplifies reporting by combining fact and dimension data
-- ============================================================================

-- Drop view if it exists
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_weather_by_state')
    DROP VIEW vw_weather_by_state;
GO

CREATE VIEW vw_weather_by_state
AS
SELECT 
    w.weather_observation_id,
    loc.state_name,
    loc.state_code,
    loc.region,
    d.date_value,
    d.month_name,
    d.season,
    d.year,
    w.temperature_2m,
    w.relative_humidity_2m,
    w.rain,
    w.wind_speed_10m,
    w.wind_direction_10m,
    w.observation_timestamp,
    w.data_source
FROM fact_weather_observations w
INNER JOIN dim_location loc ON w.location_id = loc.location_id
INNER JOIN dim_date d ON w.date_id = d.date_id
WHERE loc.state_code IN ('CA', 'TX', 'NY', 'FL', 'AZ')  -- Filter for major states
    AND d.year >= 2023;  -- Filter for recent data
GO

-- ============================================================================
-- View 2: vw_unhealthy_aqi_measurements
-- ============================================================================
-- Description: This view shows AQI measurements that are unhealthy or worse
--              (AQI > 100). It joins fact_aqi_measurements with dim_location,
--              dim_date, dim_pollutant_type, and lookup_aqi_category tables.
--
-- Usefulness:
--   - Critical for health monitoring and alerts
--   - Helps identify locations with poor air quality
--   - Enables quick identification of problematic pollutants
--   - Useful for regulatory compliance and public health reporting
--   - Supports emergency response planning
-- ============================================================================

-- Drop view if it exists
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_unhealthy_aqi_measurements')
    DROP VIEW vw_unhealthy_aqi_measurements;
GO

CREATE VIEW vw_unhealthy_aqi_measurements
AS
SELECT 
    a.aqi_measurement_id,
    loc.state_name,
    loc.state_code,
    loc.region,
    d.date_value,
    d.month_name,
    d.season,
    p.pollutant_code,
    p.pollutant_name,
    p.unit_of_measure,
    a.pollutant_concentration,
    a.aqi_value,
    cat.category_name AS aqi_category,
    cat.health_message,
    cat.color_code AS category_color,
    a.measurement_timestamp,
    a.is_primary_pollutant,
    a.data_source
FROM fact_aqi_measurements a
INNER JOIN dim_location loc ON a.location_id = loc.location_id
INNER JOIN dim_date d ON a.date_id = d.date_id
INNER JOIN dim_pollutant_type p ON a.pollutant_id = p.pollutant_id
LEFT JOIN lookup_aqi_category cat ON a.aqi_category_id = cat.aqi_category_id
WHERE a.aqi_value > 100  -- Filter for unhealthy air quality (Moderate and above)
    AND a.is_primary_pollutant = 1;  -- Focus on primary pollutants
GO

-- ============================================================================
-- View 3: vw_aqi_summary_by_location_season
-- ============================================================================
-- Description: This view provides a summary of AQI measurements grouped by
--              location and season. It aggregates data from fact_aqi_measurements
--              joined with dimension tables and filters for specific regions.
--
-- Usefulness:
--   - Enables seasonal air quality trend analysis
--   - Helps compare air quality across different geographic regions
--   - Useful for identifying seasonal patterns (e.g., winter inversions)
--   - Supports data-driven decision making for environmental policies
--   - Simplifies reporting by pre-aggregating data
-- ============================================================================

-- Drop view if it exists
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_aqi_summary_by_location_season')
    DROP VIEW vw_aqi_summary_by_location_season;
GO

CREATE VIEW vw_aqi_summary_by_location_season
AS
SELECT 
    loc.state_name,
    loc.state_code,
    loc.region,
    d.season,
    d.year,
    p.pollutant_name,
    COUNT(*) AS measurement_count,
    AVG(a.aqi_value) AS avg_aqi_value,
    MIN(a.aqi_value) AS min_aqi_value,
    MAX(a.aqi_value) AS max_aqi_value,
    AVG(a.pollutant_concentration) AS avg_concentration
FROM fact_aqi_measurements a
INNER JOIN dim_location loc ON a.location_id = loc.location_id
INNER JOIN dim_date d ON a.date_id = d.date_id
INNER JOIN dim_pollutant_type p ON a.pollutant_id = p.pollutant_id
WHERE loc.region IN ('West', 'South')  -- Filter for specific regions
    AND d.year >= 2023  -- Filter for recent years
GROUP BY 
    loc.state_name,
    loc.state_code,
    loc.region,
    d.season,
    d.year,
    p.pollutant_name;
GO

-- ============================================================================
-- Verification: Display view information
-- ============================================================================

PRINT '============================================================================';
PRINT 'Views Created Successfully!';
PRINT '============================================================================';
PRINT 'View 1: vw_weather_by_state';
PRINT 'View 2: vw_unhealthy_aqi_measurements';
PRINT 'View 3: vw_aqi_summary_by_location_season';
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Views Creation Script
-- ============================================================================

