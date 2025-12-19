-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: delete_all_data.sql
-- Description: This script deletes all data from all tables in the correct order
--              to respect foreign key constraints and resets IDENTITY seeds.
--              Order: Fact tables first, then dimension/lookup tables
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 1: Delete data from Fact Tables (Transactional Tables) FIRST
--         These tables reference dimension tables, so they must be deleted first
-- ============================================================================

-- Delete from fact_weather_observations (references dim_location and dim_date)
DELETE FROM fact_weather_observations;
DBCC CHECKIDENT ('fact_weather_observations', RESEED, 0);
GO

-- Delete from fact_aqi_measurements (references dim_location, dim_date, dim_pollutant_type, lookup_aqi_category)
DELETE FROM fact_aqi_measurements;
DBCC CHECKIDENT ('fact_aqi_measurements', RESEED, 0);
GO

-- Delete from audit_aqi_category
DELETE FROM audit_aqi_category;
DBCC CHECKIDENT ('audit_aqi_category', RESEED, 0);
GO

-- ============================================================================
-- Step 2: Delete data from Lookup Table
-- ============================================================================

DELETE FROM lookup_aqi_category;
DBCC CHECKIDENT ('lookup_aqi_category', RESEED, 0);
GO

-- ============================================================================
-- Step 3: Delete data from Dimension Tables
--         These can be deleted after fact tables are cleared
-- ============================================================================

-- Delete from dim_pollutant_type
DELETE FROM dim_pollutant_type;
DBCC CHECKIDENT ('dim_pollutant_type', RESEED, 0);
GO

-- Delete from dim_date
DELETE FROM dim_date;
DBCC CHECKIDENT ('dim_date', RESEED, 0);
GO

-- Delete from dim_location
DELETE FROM dim_location;
DBCC CHECKIDENT ('dim_location', RESEED, 0);
GO

-- ============================================================================
-- Step 4: Verify all tables are empty
-- ============================================================================

-- Check counts (should all be 0)
SELECT 'dim_location' AS TableName, COUNT(*) AS RecordCount FROM dim_location
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'dim_pollutant_type', COUNT(*) FROM dim_pollutant_type
UNION ALL
SELECT 'lookup_aqi_category', COUNT(*) FROM lookup_aqi_category
UNION ALL
SELECT 'fact_weather_observations', COUNT(*) FROM fact_weather_observations
UNION ALL
SELECT 'fact_aqi_measurements', COUNT(*) FROM fact_aqi_measurements
UNION ALL
SELECT 'audit_aqi_category', COUNT(*) FROM audit_aqi_category;
GO

-- ============================================================================
-- End of Data Deletion Script
-- ============================================================================
-- All tables should now be empty and IDENTITY seeds reset to 0
-- Next step: Run populate_tables.sql to repopulate with correct data
-- ============================================================================
