-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: drop_stored_procedure.sql
-- Description: This script drops the stored procedure created for the project
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop Stored Procedure
-- ============================================================================

IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_GetAverageAQIByLocation')
BEGIN
    DROP PROCEDURE sp_GetAverageAQIByLocation;
    PRINT 'Stored procedure sp_GetAverageAQIByLocation dropped successfully.';
END
ELSE
    PRINT 'Stored procedure sp_GetAverageAQIByLocation does not exist.';
GO

-- ============================================================================
-- End of Drop Stored Procedure Script
-- ============================================================================

