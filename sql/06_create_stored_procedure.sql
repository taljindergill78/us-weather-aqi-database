-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: create_stored_procedure.sql
-- Description: This script creates a stored procedure for the database.
--              Stored Procedure: sp_GetAverageAQIByLocation
--              Purpose: Calculates and returns average AQI for a specific location
--                      within a date range
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop stored procedure if it exists
-- ============================================================================

IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_GetAverageAQIByLocation')
    DROP PROCEDURE sp_GetAverageAQIByLocation;
GO

-- ============================================================================
-- Create Stored Procedure: sp_GetAverageAQIByLocation
-- ============================================================================
-- Description: This stored procedure calculates the average AQI value for a
--              specific location (state) within a given date range.
--              It joins fact_aqi_measurements with dim_location and dim_date
--              to provide comprehensive AQI analysis.
--
-- Parameters:
--   @StateCode VARCHAR(2) - Two-letter state code (e.g., 'CA', 'TX', 'NY')
--   @StartDate DATE - Start date for the analysis period
--   @EndDate DATE - End date for the analysis period
--
-- Returns:
--   Result set with location details and average AQI statistics
--
-- Usefulness:
--   - Provides quick access to location-specific AQI analysis
--   - Enables time-period based air quality assessment
--   - Useful for reporting and decision-making
--   - Reduces code duplication by encapsulating complex query logic
--   - Improves performance through stored execution plan
-- ============================================================================

CREATE PROCEDURE sp_GetAverageAQIByLocation
    @StateCode VARCHAR(2),
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Validate parameters
    IF @StateCode IS NULL OR LEN(@StateCode) <> 2
    BEGIN
        RAISERROR('Invalid state code. Please provide a valid 2-letter state code.', 16, 1);
        RETURN;
    END
    
    IF @StartDate IS NULL OR @EndDate IS NULL
    BEGIN
        RAISERROR('Start date and end date are required.', 16, 1);
        RETURN;
    END
    
    IF @StartDate > @EndDate
    BEGIN
        RAISERROR('Start date must be before or equal to end date.', 16, 1);
        RETURN;
    END
    
    -- Calculate average AQI for the specified location and date range
    SELECT 
        loc.state_code,
        loc.state_name,
        loc.region,
        @StartDate AS analysis_start_date,
        @EndDate AS analysis_end_date,
        COUNT(*) AS total_measurements,
        AVG(a.aqi_value) AS average_aqi,
        MIN(a.aqi_value) AS min_aqi,
        MAX(a.aqi_value) AS max_aqi,
        COUNT(DISTINCT p.pollutant_id) AS pollutant_types_count,
        COUNT(DISTINCT d.date_id) AS days_with_data
    FROM fact_aqi_measurements a
    INNER JOIN dim_location loc ON a.location_id = loc.location_id
    INNER JOIN dim_date d ON a.date_id = d.date_id
    INNER JOIN dim_pollutant_type p ON a.pollutant_id = p.pollutant_id
    WHERE loc.state_code = @StateCode
        AND d.date_value >= @StartDate
        AND d.date_value <= @EndDate
    GROUP BY 
        loc.state_code,
        loc.state_name,
        loc.region;
    
    -- If no results found, return a message
    IF @@ROWCOUNT = 0
    BEGIN
        PRINT 'No AQI data found for state ' + @StateCode + ' between ' + 
              CAST(@StartDate AS VARCHAR) + ' and ' + CAST(@EndDate AS VARCHAR);
    END
END;
GO

-- ============================================================================
-- End of Stored Procedure Creation Script
-- ============================================================================
-- Stored Procedure Created:
--   sp_GetAverageAQIByLocation - Calculates average AQI by location and date range
-- ============================================================================

