-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: create_cursor.sql
-- Description: This script creates a cursor demonstration for the database.
--              Cursor: crs_UpdateAQICategory
--              Purpose: Updates aqi_category_id in fact_aqi_measurements
--                      based on AQI value ranges using cursor processing
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Create Cursor: crs_UpdateAQICategory
-- ============================================================================
-- Description: This cursor iterates through AQI measurements that don't have
--              an aqi_category_id assigned and updates them based on the
--              AQI value ranges defined in lookup_aqi_category table.
--
-- Purpose:
--   - Demonstrates cursor usage for row-by-row processing
--   - Updates aqi_category_id based on AQI value ranges
--   - Processes records sequentially when set-based operations need
--     row-by-row logic
--
-- Usefulness:
--   - Useful for batch processing when complex logic is required per row
--   - Demonstrates cursor capabilities for data maintenance tasks
--   - Can be used when set-based updates are not feasible
--   - Useful for data migration or correction scenarios
-- ============================================================================

-- Note: Cursors are typically created inline within stored procedures or batches
-- For demonstration, we'll create a script that shows cursor usage

-- This script demonstrates cursor creation and usage
-- Cursors are created and used within a batch, not stored as objects

-- ============================================================================
-- Cursor Demonstration Script
-- ============================================================================

-- Declare variables for cursor processing
DECLARE @aqi_measurement_id BIGINT;
DECLARE @aqi_value DECIMAL(6, 2);
DECLARE @aqi_category_id INT;
DECLARE @rows_processed INT = 0;
DECLARE @rows_updated INT = 0;

PRINT '============================================================================';
PRINT 'CURSOR DEMONSTRATION: Updating AQI Category IDs';
PRINT '============================================================================';
PRINT 'Starting cursor processing...';
PRINT '';

-- Declare and define the cursor
DECLARE crs_UpdateAQICategory CURSOR FOR
SELECT 
    a.aqi_measurement_id,
    a.aqi_value
FROM fact_aqi_measurements a
WHERE a.aqi_category_id IS NULL  -- Process only records without category
    AND a.aqi_value IS NOT NULL
ORDER BY a.aqi_measurement_id;

-- Open the cursor
OPEN crs_UpdateAQICategory;

-- Fetch the first row
FETCH NEXT FROM crs_UpdateAQICategory
INTO @aqi_measurement_id, @aqi_value;

-- Process rows while there are more to fetch
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @rows_processed = @rows_processed + 1;
    
    -- Determine category_id based on AQI value
    -- Match against lookup_aqi_category table
    SELECT @aqi_category_id = aqi_category_id
    FROM lookup_aqi_category
    WHERE @aqi_value >= min_aqi_value 
        AND @aqi_value <= max_aqi_value;
    
    -- Update the record with the appropriate category_id
    IF @aqi_category_id IS NOT NULL
    BEGIN
        UPDATE fact_aqi_measurements
        SET aqi_category_id = @aqi_category_id
        WHERE aqi_measurement_id = @aqi_measurement_id;
        
        SET @rows_updated = @rows_updated + 1;
        
        -- Print progress (optional, can be commented out for large datasets)
        IF @rows_processed % 5 = 0
        BEGIN
            PRINT 'Processed ' + CAST(@rows_processed AS VARCHAR) + ' records...';
        END
    END
    
    -- Fetch the next row
    FETCH NEXT FROM crs_UpdateAQICategory
    INTO @aqi_measurement_id, @aqi_value;
END

-- Close the cursor
CLOSE crs_UpdateAQICategory;

-- Deallocate the cursor
DEALLOCATE crs_UpdateAQICategory;

-- Display summary
PRINT '';
PRINT '============================================================================';
PRINT 'Cursor processing completed!';
PRINT '============================================================================';
PRINT 'Total records processed: ' + CAST(@rows_processed AS VARCHAR);
PRINT 'Total records updated: ' + CAST(@rows_updated AS VARCHAR);
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Cursor Creation and Demonstration Script
-- ============================================================================
-- Note: This cursor is created and executed in this script
--       For cleanup, the cursor is automatically deallocated at the end
-- ============================================================================

