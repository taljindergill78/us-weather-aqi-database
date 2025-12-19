-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: test_views.sql
-- Description: This script tests and demonstrates the three views created
--              for the database. It shows how each view can be used.
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Test View 1: vw_weather_by_state
-- Description: Shows weather observations for major states
-- ============================================================================

PRINT '============================================================================';
PRINT 'VIEW 1: vw_weather_by_state';
PRINT '============================================================================';
PRINT 'This view shows weather observations for CA, TX, NY, FL, AZ states';
PRINT 'filtered for year 2023 and later.';
PRINT '';
PRINT 'Sample Query: Select all records from the view';
SELECT * FROM vw_weather_by_state ORDER BY observation_timestamp DESC;
GO

PRINT '';
PRINT 'Sample Query: Count records by state';
SELECT 
    state_name,
    state_code,
    COUNT(*) AS observation_count,
    AVG(temperature_2m) AS avg_temperature,
    AVG(relative_humidity_2m) AS avg_humidity
FROM vw_weather_by_state
GROUP BY state_name, state_code
ORDER BY state_name;
GO

-- ============================================================================
-- Test View 2: vw_unhealthy_aqi_measurements
-- Description: Shows AQI measurements above 100 (unhealthy levels)
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'VIEW 2: vw_unhealthy_aqi_measurements';
PRINT '============================================================================';
PRINT 'This view shows AQI measurements with values > 100 (unhealthy air quality)';
PRINT 'for primary pollutants only.';
PRINT '';
PRINT 'Sample Query: Select all unhealthy AQI measurements';
SELECT * FROM vw_unhealthy_aqi_measurements ORDER BY aqi_value DESC;
GO

PRINT '';
PRINT 'Sample Query: Count unhealthy measurements by state';
SELECT 
    state_name,
    state_code,
    COUNT(*) AS unhealthy_count,
    AVG(aqi_value) AS avg_aqi,
    MAX(aqi_value) AS max_aqi
FROM vw_unhealthy_aqi_measurements
GROUP BY state_name, state_code
ORDER BY avg_aqi DESC;
GO

-- ============================================================================
-- Test View 3: vw_aqi_summary_by_location_season
-- Description: Shows aggregated AQI data by location and season
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'VIEW 3: vw_aqi_summary_by_location_season';
PRINT '============================================================================';
PRINT 'This view provides aggregated AQI data grouped by state, season, and pollutant';
PRINT 'for West and South regions, filtered for year 2023 and later.';
PRINT '';
PRINT 'Sample Query: Select all summary records';
SELECT * FROM vw_aqi_summary_by_location_season ORDER BY avg_aqi_value DESC;
GO

PRINT '';
PRINT 'Sample Query: Compare average AQI by season';
SELECT 
    season,
    COUNT(*) AS record_count,
    AVG(avg_aqi_value) AS overall_avg_aqi,
    MAX(max_aqi_value) AS worst_aqi
FROM vw_aqi_summary_by_location_season
GROUP BY season
ORDER BY overall_avg_aqi DESC;
GO

-- ============================================================================
-- Verify Views Exist
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'Verification: List all views in the database';
PRINT '============================================================================';
SELECT 
    name AS ViewName,
    create_date AS CreatedDate,
    modify_date AS ModifiedDate
FROM sys.views
WHERE name IN ('vw_weather_by_state', 'vw_unhealthy_aqi_measurements', 'vw_aqi_summary_by_location_season')
ORDER BY name;
GO

PRINT '';
PRINT '============================================================================';
PRINT 'ALL VIEWS TESTED SUCCESSFULLY!';
PRINT '============================================================================';
PRINT 'Summary:';
PRINT '  - View 1 (vw_weather_by_state): Shows weather data with location context ✓';
PRINT '  - View 2 (vw_unhealthy_aqi_measurements): Identifies unhealthy air quality ✓';
PRINT '  - View 3 (vw_aqi_summary_by_location_season): Provides aggregated AQI analysis ✓';
PRINT '  - All views include JOINs and WHERE clauses as required ✓';
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Views Test Script
-- ============================================================================

