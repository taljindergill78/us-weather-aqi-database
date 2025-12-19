-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: drop_audit_triggers.sql
-- Description: This script drops all audit triggers created for the project
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop Audit Triggers
-- ============================================================================

-- Drop INSERT trigger
IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_INSERT')
BEGIN
    DROP TRIGGER trg_lookup_aqi_category_INSERT;
    PRINT 'Trigger trg_lookup_aqi_category_INSERT dropped successfully.';
END
ELSE
    PRINT 'Trigger trg_lookup_aqi_category_INSERT does not exist.';
GO

-- Drop UPDATE trigger
IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_UPDATE')
BEGIN
    DROP TRIGGER trg_lookup_aqi_category_UPDATE;
    PRINT 'Trigger trg_lookup_aqi_category_UPDATE dropped successfully.';
END
ELSE
    PRINT 'Trigger trg_lookup_aqi_category_UPDATE does not exist.';
GO

-- Drop DELETE trigger
IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_DELETE')
BEGIN
    DROP TRIGGER trg_lookup_aqi_category_DELETE;
    PRINT 'Trigger trg_lookup_aqi_category_DELETE dropped successfully.';
END
ELSE
    PRINT 'Trigger trg_lookup_aqi_category_DELETE does not exist.';
GO

PRINT '';
PRINT 'All audit triggers have been dropped.';
GO

-- ============================================================================
-- End of Drop Audit Triggers Script
-- ============================================================================

