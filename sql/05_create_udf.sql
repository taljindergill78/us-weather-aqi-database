-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: create_udf.sql
-- Description: This script creates a User-Defined Function (UDF) for the database.
--              Function: fn_GetAQICategoryName
--              Purpose: Returns the AQI category name based on AQI value
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop function if it exists
-- ============================================================================

IF EXISTS (SELECT * FROM sys.objects WHERE name = 'fn_GetAQICategoryName' AND type = 'FN')
    DROP FUNCTION fn_GetAQICategoryName;
GO

-- ============================================================================
-- Create User-Defined Function: fn_GetAQICategoryName
-- ============================================================================
-- Description: This scalar function determines the AQI category name based on
--              the AQI value provided. It uses the standard EPA AQI breakpoints:
--              0-50: Good
--              51-100: Moderate
--              101-150: Unhealthy for Sensitive Groups
--              151-200: Unhealthy
--              201-300: Very Unhealthy
--              301-500: Hazardous
--
-- Parameters:
--   @AQIValue DECIMAL(6,2) - The AQI value to categorize
--
-- Returns:
--   VARCHAR(100) - The name of the AQI category
--
-- Usefulness:
--   - Provides consistent AQI categorization across queries
--   - Eliminates need to repeat CASE statements in multiple queries
--   - Makes code more readable and maintainable
--   - Can be used in SELECT statements, WHERE clauses, and ORDER BY clauses
--   - Ensures consistent categorization logic throughout the database
-- ============================================================================

CREATE FUNCTION fn_GetAQICategoryName(@AQIValue DECIMAL(6,2))
RETURNS VARCHAR(100)
AS
BEGIN
    DECLARE @CategoryName VARCHAR(100);
    
    -- Determine category based on AQI value ranges
    IF @AQIValue IS NULL
        SET @CategoryName = 'Unknown';
    ELSE IF @AQIValue <= 50
        SET @CategoryName = 'Good';
    ELSE IF @AQIValue <= 100
        SET @CategoryName = 'Moderate';
    ELSE IF @AQIValue <= 150
        SET @CategoryName = 'Unhealthy for Sensitive Groups';
    ELSE IF @AQIValue <= 200
        SET @CategoryName = 'Unhealthy';
    ELSE IF @AQIValue <= 300
        SET @CategoryName = 'Very Unhealthy';
    ELSE IF @AQIValue <= 500
        SET @CategoryName = 'Hazardous';
    ELSE
        SET @CategoryName = 'Beyond Hazardous';
    
    RETURN @CategoryName;
END;
GO

-- ============================================================================
-- End of User-Defined Function Creation Script
-- ============================================================================
-- Function Created:
--   fn_GetAQICategoryName - Returns AQI category name based on AQI value
-- ============================================================================

