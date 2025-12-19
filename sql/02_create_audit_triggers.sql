-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: create_audit_triggers.sql
-- Description: This script creates triggers to automatically audit changes
--              made to the lookup_aqi_category table.
--              Triggers: INSERT, UPDATE, DELETE
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 1: Drop existing triggers if they exist (for clean recreation)
-- ============================================================================

IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_INSERT')
    DROP TRIGGER trg_lookup_aqi_category_INSERT;
GO

IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_UPDATE')
    DROP TRIGGER trg_lookup_aqi_category_UPDATE;
GO

IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'trg_lookup_aqi_category_DELETE')
    DROP TRIGGER trg_lookup_aqi_category_DELETE;
GO

-- ============================================================================
-- Step 2: Create INSERT Trigger
-- Description: Captures new records inserted into lookup_aqi_category
-- ============================================================================

CREATE TRIGGER trg_lookup_aqi_category_INSERT
ON lookup_aqi_category
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO audit_aqi_category (
        aqi_category_id,
        category_code,
        category_name,
        min_aqi_value,
        max_aqi_value,
        health_message,
        color_code,
        operation_type,
        changed_by,
        change_timestamp,
        old_values
    )
    SELECT 
        i.aqi_category_id,
        i.category_code,
        i.category_name,
        i.min_aqi_value,
        i.max_aqi_value,
        i.health_message,
        i.color_code,
        'INSERT' AS operation_type,
        SYSTEM_USER AS changed_by,
        GETDATE() AS change_timestamp,
        NULL AS old_values  -- No old values for INSERT operations
    FROM inserted i;
END;
GO

-- ============================================================================
-- Step 3: Create UPDATE Trigger
-- Description: Captures records updated in lookup_aqi_category
--              Stores old values in old_values column
-- ============================================================================

CREATE TRIGGER trg_lookup_aqi_category_UPDATE
ON lookup_aqi_category
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO audit_aqi_category (
        aqi_category_id,
        category_code,
        category_name,
        min_aqi_value,
        max_aqi_value,
        health_message,
        color_code,
        operation_type,
        changed_by,
        change_timestamp,
        old_values
    )
    SELECT 
        i.aqi_category_id,
        i.category_code,
        i.category_name,
        i.min_aqi_value,
        i.max_aqi_value,
        i.health_message,
        i.color_code,
        'UPDATE' AS operation_type,
        SYSTEM_USER AS changed_by,
        GETDATE() AS change_timestamp,
        -- Store old values as JSON-like string for UPDATE operations
        CONCAT(
            'OLD VALUES: category_code=', d.category_code,
            ', category_name=', d.category_name,
            ', min_aqi_value=', CAST(d.min_aqi_value AS VARCHAR),
            ', max_aqi_value=', CAST(d.max_aqi_value AS VARCHAR),
            ', health_message=', ISNULL(d.health_message, 'NULL'),
            ', color_code=', ISNULL(d.color_code, 'NULL')
        ) AS old_values
    FROM inserted i
    INNER JOIN deleted d ON i.aqi_category_id = d.aqi_category_id;
END;
GO

-- ============================================================================
-- Step 4: Create DELETE Trigger
-- Description: Captures records deleted from lookup_aqi_category
-- ============================================================================

CREATE TRIGGER trg_lookup_aqi_category_DELETE
ON lookup_aqi_category
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO audit_aqi_category (
        aqi_category_id,
        category_code,
        category_name,
        min_aqi_value,
        max_aqi_value,
        health_message,
        color_code,
        operation_type,
        changed_by,
        change_timestamp,
        old_values
    )
    SELECT 
        d.aqi_category_id,
        d.category_code,
        d.category_name,
        d.min_aqi_value,
        d.max_aqi_value,
        d.health_message,
        d.color_code,
        'DELETE' AS operation_type,
        SYSTEM_USER AS changed_by,
        GETDATE() AS change_timestamp,
        NULL AS old_values  -- No old values needed for DELETE operations
    FROM deleted d;
END;
GO

-- ============================================================================
-- End of Audit Triggers Creation Script
-- ============================================================================
-- Triggers Created:
--   1. trg_lookup_aqi_category_INSERT - Captures INSERT operations
--   2. trg_lookup_aqi_category_UPDATE - Captures UPDATE operations
--   3. trg_lookup_aqi_category_DELETE - Captures DELETE operations
-- ============================================================================

