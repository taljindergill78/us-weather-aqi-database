-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: drop_views.sql
-- Description: This script drops all views created for the project
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop Views
-- ============================================================================

-- Drop View 1: vw_weather_by_state
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_weather_by_state')
BEGIN
    DROP VIEW vw_weather_by_state;
    PRINT 'View vw_weather_by_state dropped successfully.';
END
ELSE
    PRINT 'View vw_weather_by_state does not exist.';
GO

-- Drop View 2: vw_unhealthy_aqi_measurements
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_unhealthy_aqi_measurements')
BEGIN
    DROP VIEW vw_unhealthy_aqi_measurements;
    PRINT 'View vw_unhealthy_aqi_measurements dropped successfully.';
END
ELSE
    PRINT 'View vw_unhealthy_aqi_measurements does not exist.';
GO

-- Drop View 3: vw_aqi_summary_by_location_season
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_aqi_summary_by_location_season')
BEGIN
    DROP VIEW vw_aqi_summary_by_location_season;
    PRINT 'View vw_aqi_summary_by_location_season dropped successfully.';
END
ELSE
    PRINT 'View vw_aqi_summary_by_location_season does not exist.';
GO

PRINT '';
PRINT 'All views have been dropped.';
GO

-- ============================================================================
-- End of Drop Views Script
-- ============================================================================

