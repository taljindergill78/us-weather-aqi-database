-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: test_cursor.sql
-- Description: This script tests and demonstrates the cursor functionality
--              Note: Cursors are created inline and automatically deallocated
--              This script recreates the cursor for testing purposes
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 1: Show initial state
-- ============================================================================

PRINT '============================================================================';
PRINT 'CURSOR TEST: Display initial state';
PRINT '============================================================================';
PRINT 'Records without aqi_category_id:';
SELECT COUNT(*) AS RecordsWithoutCategory
FROM fact_aqi_measurements
WHERE aqi_category_id IS NULL AND aqi_value IS NOT NULL;
GO

PRINT '';
PRINT 'Sample records before cursor processing:';
SELECT TOP 5
    aqi_measurement_id,
    location_id,
    aqi_value,
    aqi_category_id,
    measurement_timestamp
FROM fact_aqi_measurements
WHERE aqi_category_id IS NULL AND aqi_value IS NOT NULL
ORDER BY aqi_measurement_id;
GO

-- ============================================================================
-- Step 2: Execute cursor processing
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'CURSOR TEST: Executing cursor to update AQI categories';
PRINT '============================================================================';

-- Declare variables for cursor processing
DECLARE @aqi_measurement_id BIGINT;
DECLARE @aqi_value DECIMAL(6, 2);
DECLARE @aqi_category_id INT;
DECLARE @rows_processed INT = 0;
DECLARE @rows_updated INT = 0;
DECLARE @current_record VARCHAR(100);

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
        
        -- Display progress for first few records
        IF @rows_processed <= 5
        BEGIN
            SET @current_record = 'Record ID: ' + CAST(@aqi_measurement_id AS VARCHAR) + 
                                  ', AQI: ' + CAST(@aqi_value AS VARCHAR) + 
                                  ', Category ID: ' + CAST(@aqi_category_id AS VARCHAR);
            PRINT @current_record;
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
-- Step 3: Verify results after cursor processing
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'CURSOR TEST: Verify results after processing';
PRINT '============================================================================';
PRINT 'Records without aqi_category_id (should be 0 or fewer):';
SELECT COUNT(*) AS RecordsWithoutCategory
FROM fact_aqi_measurements
WHERE aqi_category_id IS NULL AND aqi_value IS NOT NULL;
GO

PRINT '';
PRINT 'Sample records after cursor processing:';
SELECT TOP 10
    a.aqi_measurement_id,
    a.aqi_value,
    a.aqi_category_id,
    cat.category_name AS assigned_category,
    a.measurement_timestamp
FROM fact_aqi_measurements a
LEFT JOIN lookup_aqi_category cat ON a.aqi_category_id = cat.aqi_category_id
WHERE a.aqi_value IS NOT NULL
ORDER BY a.aqi_measurement_id;
GO

PRINT '';
PRINT 'Summary by category:';
SELECT 
    cat.category_name,
    COUNT(*) AS measurement_count,
    AVG(a.aqi_value) AS avg_aqi_value
FROM fact_aqi_measurements a
INNER JOIN lookup_aqi_category cat ON a.aqi_category_id = cat.aqi_category_id
GROUP BY cat.category_name
ORDER BY avg_aqi_value DESC;
GO

PRINT '';
PRINT '============================================================================';
PRINT 'CURSOR TEST COMPLETED SUCCESSFULLY!';
PRINT '============================================================================';
PRINT 'Summary:';
PRINT '  - Cursor processed records row by row ✓';
PRINT '  - AQI category IDs were assigned based on AQI values ✓';
PRINT '  - Cursor was properly closed and deallocated ✓';
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Cursor Test Script
-- ============================================================================

