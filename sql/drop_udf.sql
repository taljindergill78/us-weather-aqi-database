-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: drop_udf.sql
-- Description: This script drops the User-Defined Function created for the project
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop User-Defined Function
-- ============================================================================

IF EXISTS (SELECT * FROM sys.objects WHERE name = 'fn_GetAQICategoryName' AND type = 'FN')
BEGIN
    DROP FUNCTION fn_GetAQICategoryName;
    PRINT 'Function fn_GetAQICategoryName dropped successfully.';
END
ELSE
    PRINT 'Function fn_GetAQICategoryName does not exist.';
GO

-- ============================================================================
-- End of Drop UDF Script
-- ============================================================================

