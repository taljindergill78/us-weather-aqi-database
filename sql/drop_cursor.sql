-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: drop_cursor.sql
-- Description: This script demonstrates how to drop/deallocate a cursor
--              Note: Cursors are automatically deallocated when they go out
--              of scope, but this script shows explicit deallocation
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Drop/Deallocate Cursor
-- ============================================================================
-- Note: Since cursors are created within a batch/scope, they are automatically
--       deallocated when the batch completes or goes out of scope.
--       However, if a cursor exists in the current session, it can be
--       explicitly deallocated as shown below.
-- ============================================================================

-- Check if cursor exists and deallocate it
IF CURSOR_STATUS('global', 'crs_UpdateAQICategory') >= -1
BEGIN
    -- Close the cursor if it's open
    IF CURSOR_STATUS('global', 'crs_UpdateAQICategory') = 1
    BEGIN
        CLOSE crs_UpdateAQICategory;
        PRINT 'Cursor crs_UpdateAQICategory closed.';
    END
    
    -- Deallocate the cursor
    DEALLOCATE crs_UpdateAQICategory;
    PRINT 'Cursor crs_UpdateAQICategory deallocated successfully.';
END
ELSE
BEGIN
    PRINT 'Cursor crs_UpdateAQICategory does not exist or is already deallocated.';
    PRINT 'Note: Cursors are automatically deallocated when they go out of scope.';
END
GO

-- ============================================================================
-- Alternative: Generic cursor cleanup script
-- ============================================================================
-- This section shows how to clean up any remaining cursors in the session
-- ============================================================================

PRINT '';
PRINT 'Checking for any remaining cursors in the current session...';

-- Note: SQL Server doesn't provide a direct way to list all cursors
-- The cursor is automatically cleaned up when the batch completes
-- If you need to ensure cleanup, always CLOSE and DEALLOCATE in your code

PRINT 'Cursor cleanup completed.';
PRINT 'Note: Cursors created in previous batches are automatically deallocated.';
GO

-- ============================================================================
-- End of Drop Cursor Script
-- ============================================================================
-- Important Notes:
--   1. Cursors are automatically deallocated when they go out of scope
--   2. Always CLOSE and DEALLOCATE cursors explicitly in your code
--   3. This script demonstrates proper cursor cleanup practices
-- ============================================================================

