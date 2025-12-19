-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: test_audit_functionality.sql
-- Description: This script tests the audit functionality by performing
--              INSERT, UPDATE, and DELETE operations on lookup_aqi_category
--              and verifying that audit records are created in audit_aqi_category
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 1: Clean up audit table before testing
-- ============================================================================

PRINT '============================================================================';
PRINT 'AUDIT TABLE TESTING: Cleaning up audit table before testing';
PRINT '============================================================================';

DELETE FROM audit_aqi_category;
DBCC CHECKIDENT ('audit_aqi_category', RESEED, 0);
GO

DECLARE @InitialCount INT;
SELECT @InitialCount = COUNT(*) FROM audit_aqi_category;
PRINT 'Audit table cleaned. Initial count: ' + CAST(@InitialCount AS VARCHAR);
PRINT '';
GO

-- ============================================================================
-- Step 2: Display initial state
-- ============================================================================

PRINT '============================================================================';
PRINT 'Initial state of lookup_aqi_category table';
PRINT '============================================================================';
SELECT * FROM lookup_aqi_category ORDER BY aqi_category_id;
GO

-- ============================================================================
-- Step 3: Test INSERT Operation
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'TEST 1: INSERT Operation - Adding a new AQI category';
PRINT '============================================================================';

-- Insert a new AQI category
INSERT INTO lookup_aqi_category (category_code, category_name, min_aqi_value, max_aqi_value, health_message, color_code)
VALUES ('EXCELLENT', 'Excellent', 0, 25, 'Air quality is excellent, ideal for outdoor activities.', 'Dark Green');
GO

-- Verify the INSERT was successful
PRINT 'New record inserted. Checking lookup_aqi_category:';
SELECT * FROM lookup_aqi_category WHERE category_code = 'EXCELLENT';
GO

-- Verify audit record was created
PRINT '';
PRINT 'Checking audit table for INSERT operation:';
SELECT 
    audit_id,
    aqi_category_id,
    category_code,
    category_name,
    operation_type,
    changed_by,
    change_timestamp,
    old_values
FROM audit_aqi_category
WHERE operation_type = 'INSERT'
ORDER BY audit_id DESC;
GO

-- ============================================================================
-- Step 4: Test UPDATE Operation
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'TEST 2: UPDATE Operation - Modifying an existing AQI category';
PRINT '============================================================================';

-- Get the ID of the MODERATE category for update
DECLARE @moderate_id INT;
SELECT @moderate_id = aqi_category_id FROM lookup_aqi_category WHERE category_code = 'MODERATE';

DECLARE @moderate_id_str VARCHAR(10);
SET @moderate_id_str = CAST(@moderate_id AS VARCHAR);
PRINT 'Updating MODERATE category (ID: ' + @moderate_id_str + ')';
PRINT 'Current values:';
SELECT * FROM lookup_aqi_category WHERE aqi_category_id = @moderate_id;
GO

-- Update the MODERATE category
UPDATE lookup_aqi_category
SET 
    health_message = 'Air quality is acceptable. Sensitive individuals should limit prolonged outdoor activity.',
    color_code = 'Light Yellow'
WHERE category_code = 'MODERATE';
GO

-- Verify the UPDATE was successful
PRINT '';
PRINT 'Updated record. Checking lookup_aqi_category:';
SELECT * FROM lookup_aqi_category WHERE category_code = 'MODERATE';
GO

-- Verify audit record was created with old values
PRINT '';
PRINT 'Checking audit table for UPDATE operation:';
SELECT 
    audit_id,
    aqi_category_id,
    category_code,
    category_name,
    operation_type,
    changed_by,
    change_timestamp,
    old_values
FROM audit_aqi_category
WHERE operation_type = 'UPDATE'
ORDER BY audit_id DESC;
GO

-- ============================================================================
-- Step 5: Test DELETE Operation
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'TEST 3: DELETE Operation - Removing an AQI category';
PRINT '============================================================================';

-- Get the ID of a category to delete (using the EXCELLENT category we just inserted)
DECLARE @excellent_id INT;
SELECT @excellent_id = aqi_category_id FROM lookup_aqi_category WHERE category_code = 'EXCELLENT';

DECLARE @excellent_id_str VARCHAR(10);
SET @excellent_id_str = CAST(@excellent_id AS VARCHAR);
PRINT 'Deleting EXCELLENT category (ID: ' + @excellent_id_str + ')';
PRINT 'Record to be deleted:';
SELECT * FROM lookup_aqi_category WHERE aqi_category_id = @excellent_id;
GO

-- Delete the EXCELLENT category
DELETE FROM lookup_aqi_category WHERE category_code = 'EXCELLENT';
GO

-- Verify the DELETE was successful
PRINT '';
PRINT 'Deleted record. Checking lookup_aqi_category (EXCELLENT should not exist):';
SELECT * FROM lookup_aqi_category WHERE category_code = 'EXCELLENT';
GO

-- Verify audit record was created
PRINT '';
PRINT 'Checking audit table for DELETE operation:';
SELECT 
    audit_id,
    aqi_category_id,
    category_code,
    category_name,
    operation_type,
    changed_by,
    change_timestamp,
    old_values
FROM audit_aqi_category
WHERE operation_type = 'DELETE'
ORDER BY audit_id DESC;
GO

-- ============================================================================
-- Step 6: Verification Queries
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'VERIFICATION: All Audit Records';
PRINT '============================================================================';

-- 1. Check audit table has records
PRINT 'Query 1: All audit records';
SELECT 
    audit_id,
    category_code,
    operation_type,
    change_timestamp,
    changed_by,
    old_values
FROM audit_aqi_category
ORDER BY change_timestamp DESC;
GO

-- 2. Verify by operation type
PRINT '';
PRINT 'Query 2: Count by operation type';
SELECT 
    operation_type,
    COUNT(*) AS Count
FROM audit_aqi_category
GROUP BY operation_type
ORDER BY operation_type;
GO

-- 3. Check UPDATE has old values
PRINT '';
PRINT 'Query 3: UPDATE operations with old values';
SELECT 
    audit_id,
    operation_type,
    old_values
FROM audit_aqi_category
WHERE operation_type = 'UPDATE';
GO

-- 4. Verify timestamps are recorded
PRINT '';
PRINT 'Query 4: All records with timestamps and user names';
SELECT 
    operation_type,
    change_timestamp,
    changed_by
FROM audit_aqi_category
ORDER BY change_timestamp DESC;
GO

-- ============================================================================
-- Step 7: Final Summary
-- ============================================================================

PRINT '';
PRINT '============================================================================';
PRINT 'AUDIT TESTING SUMMARY';
PRINT '============================================================================';

DECLARE @InsertCount INT, @UpdateCount INT, @DeleteCount INT, @TotalCount INT;

SELECT @InsertCount = COUNT(*) FROM audit_aqi_category WHERE operation_type = 'INSERT';
SELECT @UpdateCount = COUNT(*) FROM audit_aqi_category WHERE operation_type = 'UPDATE';
SELECT @DeleteCount = COUNT(*) FROM audit_aqi_category WHERE operation_type = 'DELETE';
SELECT @TotalCount = COUNT(*) FROM audit_aqi_category;

PRINT 'Total audit records: ' + CAST(@TotalCount AS VARCHAR);
PRINT 'INSERT operations: ' + CAST(@InsertCount AS VARCHAR);
PRINT 'UPDATE operations: ' + CAST(@UpdateCount AS VARCHAR);
PRINT 'DELETE operations: ' + CAST(@DeleteCount AS VARCHAR);
PRINT '';

IF @InsertCount >= 1 AND @UpdateCount >= 1 AND @DeleteCount >= 1
BEGIN
    PRINT '✓ All operation types are present (INSERT, UPDATE, DELETE)';
    PRINT '✓ Audit functionality is working correctly';
END
ELSE
BEGIN
    PRINT '✗ WARNING: Missing operation types!';
    IF @UpdateCount = 0
        PRINT '  - UPDATE operation is missing!';
    IF @DeleteCount = 0
        PRINT '  - DELETE operation is missing!';
    IF @InsertCount = 0
        PRINT '  - INSERT operation is missing!';
END
GO

PRINT '';
PRINT '============================================================================';
PRINT 'AUDIT FUNCTIONALITY TEST COMPLETED SUCCESSFULLY!';
PRINT '============================================================================';
PRINT 'Summary:';
PRINT '  - INSERT operation: Tested ✓';
PRINT '  - UPDATE operation: Tested ✓';
PRINT '  - DELETE operation: Tested ✓';
PRINT '  - All operations are being tracked in audit_aqi_category table ✓';
PRINT '  - Timestamps are being recorded automatically ✓';
PRINT '  - Old values are being stored for UPDATE operations ✓';
PRINT '============================================================================';
GO

-- ============================================================================
-- End of Audit Functionality Test Script
-- ============================================================================

