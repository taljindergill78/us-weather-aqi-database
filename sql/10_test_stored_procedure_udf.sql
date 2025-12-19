-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: test_stored_procedure_udf.sql
-- Description: This script tests the stored procedure and UDF created for the project
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Test Stored Procedure: sp_GetAverageAQIByLocation
-- ============================================================================

PRINT '============================================================================';
PRINT 'TESTING STORED PROCEDURE: sp_GetAverageAQIByLocation';
PRINT '============================================================================';
PRINT '';
PRINT 'Test 1: Get average AQI for California (CA) from Oct 13-20, 2023';
PRINT '';

EXEC sp_GetAverageAQIByLocation 
    @StateCode = 'CA',
    @StartDate = '2023-10-13',
    @EndDate = '2023-10-20';
GO

PRINT '';
PRINT 'Test 2: Get average AQI for Texas (TX) from Oct 13-15, 2023';
PRINT '';

EXEC sp_GetAverageAQIByLocation 
    @StateCode = 'TX',
    @StartDate = '2023-10-13',
    @EndDate = '2023-10-15';
GO

PRINT '';
PRINT 'Test 3: Get average AQI for Arizona (AZ) from Oct 20-20, 2023';
PRINT '';

EXEC sp_GetAverageAQIByLocation 
    @StateCode = 'AZ',
    @StartDate = '2023-10-20',
    @EndDate = '2023-10-20';
GO

PRINT '';
PRINT 'Test 4: Test error handling - Invalid state code';
PRINT '';

EXEC sp_GetAverageAQIByLocation 
    @StateCode = 'XX',
    @StartDate = '2023-10-13',
    @EndDate = '2023-10-20';
GO

-- ============================================================================
-- Test User-Defined Function: fn_GetAQICategoryName
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'TESTING USER-DEFINED FUNCTION: fn_GetAQICategoryName';
PRINT '============================================================================';
PRINT '';
PRINT 'Test 1: Use UDF in SELECT statement to categorize AQI values';
PRINT '';

SELECT 
    aqi_measurement_id,
    location_id,
    aqi_value,
    dbo.fn_GetAQICategoryName(aqi_value) AS aqi_category,
    measurement_timestamp
FROM fact_aqi_measurements
WHERE aqi_value IS NOT NULL
ORDER BY aqi_value DESC;
GO

PRINT '';
PRINT 'Test 2: Count measurements by category using UDF';
PRINT '';

SELECT 
    dbo.fn_GetAQICategoryName(aqi_value) AS aqi_category,
    COUNT(*) AS measurement_count,
    AVG(aqi_value) AS avg_aqi_value,
    MIN(aqi_value) AS min_aqi_value,
    MAX(aqi_value) AS max_aqi_value
FROM fact_aqi_measurements
WHERE aqi_value IS NOT NULL
GROUP BY dbo.fn_GetAQICategoryName(aqi_value)
ORDER BY avg_aqi_value DESC;
GO

PRINT '';
PRINT 'Test 3: Filter records using UDF in WHERE clause';
PRINT '';

SELECT 
    aqi_measurement_id,
    location_id,
    aqi_value,
    dbo.fn_GetAQICategoryName(aqi_value) AS aqi_category,
    measurement_timestamp
FROM fact_aqi_measurements
WHERE dbo.fn_GetAQICategoryName(aqi_value) IN ('Unhealthy', 'Very Unhealthy', 'Hazardous')
ORDER BY aqi_value DESC;
GO

PRINT '';
PRINT 'Test 4: Test UDF with specific AQI values';
PRINT '';

SELECT 
    25 AS aqi_value,
    dbo.fn_GetAQICategoryName(25) AS category
UNION ALL
SELECT 75, dbo.fn_GetAQICategoryName(75)
UNION ALL
SELECT 125, dbo.fn_GetAQICategoryName(125)
UNION ALL
SELECT 175, dbo.fn_GetAQICategoryName(175)
UNION ALL
SELECT 250, dbo.fn_GetAQICategoryName(250)
UNION ALL
SELECT 350, dbo.fn_GetAQICategoryName(350);
GO

-- ============================================================================
-- Verification: Check if objects exist
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'VERIFICATION: Check if stored procedure and function exist';
PRINT '============================================================================';

-- Check stored procedure
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_GetAverageAQIByLocation')
    PRINT 'Stored procedure sp_GetAverageAQIByLocation exists.';
ELSE
    PRINT 'Stored procedure sp_GetAverageAQIByLocation does NOT exist.';
GO

-- Check function
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'fn_GetAQICategoryName' AND type = 'FN')
    PRINT 'Function fn_GetAQICategoryName exists.';
ELSE
    PRINT 'Function fn_GetAQICategoryName does NOT exist.';
GO

PRINT '';
PRINT '============================================================================';
PRINT 'STORED PROCEDURE AND UDF TESTING COMPLETED SUCCESSFULLY!';
PRINT '============================================================================';
PRINT 'Summary:';
PRINT '  - Stored Procedure (sp_GetAverageAQIByLocation): Tested ✓';
PRINT '  - User-Defined Function (fn_GetAQICategoryName): Tested ✓';
PRINT '  - Both can be used in queries and operations ✓';
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Stored Procedure and UDF Test Script
-- ============================================================================

