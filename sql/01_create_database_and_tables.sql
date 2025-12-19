-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Database: TeamWeatherAQI_DB
-- Schema Type: Star Schema (Data Warehouse)
-- Description: This script creates a star schema database for storing and 
--              analyzing US weather and air quality data.
--              The schema consists of dimension tables and fact tables
--              following the star schema design pattern.
-- ============================================================================
-- Table Structure:
--   Dimension Tables (3):
--     1. dim_location - State locations
--     2. dim_date - Date dimension with calendar attributes
--     3. dim_pollutant_type - Types of air pollutants
--   
--   Lookup Table (1):
--     1. lookup_aqi_category - AQI category lookup (required for audit demonstration)
--   
--   Fact Tables (2):
--     1. fact_weather_observations - Weather measurements (transactional)
--     2. fact_aqi_measurements - Air quality measurements (transactional)
--   
--   Audit Table (1):
--     1. audit_aqi_category - Audit trail for lookup_aqi_category (required by project)
-- ============================================================================
-- Total Tables: 7 (within 6-10 table requirement)
-- ============================================================================

-- ============================================================================
-- Step 1: Create Database
-- ============================================================================
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'TeamWeatherAQI_DB')
    DROP DATABASE TeamWeatherAQI_DB;
GO

CREATE DATABASE TeamWeatherAQI_DB;
GO

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 2: Create Dimension Tables
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Dimension Table: dim_location
-- Description: Stores location information for US states
-- ----------------------------------------------------------------------------
CREATE TABLE dim_location (
    location_id INT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for location
    state_code VARCHAR(2) NOT NULL UNIQUE,      -- US state code (e.g., CA, NY, TX)
    state_name VARCHAR(50) NOT NULL,            -- Full state name
    region VARCHAR(50),                         -- Geographic region (Northeast, South, Midwest, West)
    timezone VARCHAR(50),                       -- Time zone for the state
    created_date DATETIME2 DEFAULT GETDATE()   -- Record creation timestamp
);

-- Create indexes for dim_location
CREATE INDEX idx_state_code ON dim_location(state_code);
CREATE INDEX idx_state_name ON dim_location(state_name);
GO

-- ----------------------------------------------------------------------------
-- Dimension Table: dim_date
-- Description: Date dimension table with calendar attributes for time-based analysis
-- ----------------------------------------------------------------------------
CREATE TABLE dim_date (
    date_id INT IDENTITY(1,1) PRIMARY KEY,      -- Primary key for date
    date_value DATE NOT NULL UNIQUE,            -- Actual date value
    day_of_week VARCHAR(10),                    -- Day of week (Monday, Tuesday, etc.)
    day_number INT,                             -- Day of month (1-31)
    month_number INT,                           -- Month number (1-12)
    month_name VARCHAR(10),                      -- Month name (January, February, etc.)
    quarter INT,                                -- Quarter (1-4)
    year INT,                                   -- Year
    season VARCHAR(10),                         -- Season (Spring, Summer, Fall, Winter)
    is_weekend BIT,                             -- TRUE if weekend, FALSE if weekday
    created_date DATETIME2 DEFAULT GETDATE()  -- Record creation timestamp
);

-- Create indexes for dim_date
CREATE INDEX idx_date_value ON dim_date(date_value);
CREATE INDEX idx_year ON dim_date(year);
CREATE INDEX idx_month ON dim_date(month_number);
CREATE INDEX idx_quarter ON dim_date(quarter);
GO

-- ----------------------------------------------------------------------------
-- Dimension Table: dim_pollutant_type
-- Description: Types of air pollutants measured in the system
-- ----------------------------------------------------------------------------
CREATE TABLE dim_pollutant_type (
    pollutant_id INT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for pollutant
    pollutant_code VARCHAR(10) NOT NULL UNIQUE,  -- Pollutant code (e.g., PM2.5, O3, NO2)
    pollutant_name VARCHAR(100) NOT NULL,        -- Full pollutant name
    unit_of_measure VARCHAR(20),                 -- Unit of measurement (µg/m³, ppm, ppb)
    description VARCHAR(255),                    -- Description of the pollutant
    health_impact_level VARCHAR(50),              -- Health impact level (Low, Moderate, High, Very High)
    created_date DATETIME2 DEFAULT GETDATE()    -- Record creation timestamp
);

-- Create indexes for dim_pollutant_type
CREATE INDEX idx_pollutant_code ON dim_pollutant_type(pollutant_code);
GO

-- ----------------------------------------------------------------------------
-- Lookup Table: lookup_aqi_category
-- Description: AQI category lookup table (required for audit demonstration)
--              This is a reference/lookup table that defines AQI categories.
--              Note: In star schema terms, this is essentially a small dimension table,
--              but it's called a "lookup table" per project requirements.
-- ----------------------------------------------------------------------------
CREATE TABLE lookup_aqi_category (
    aqi_category_id INT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for AQI category
    category_code VARCHAR(20) NOT NULL UNIQUE,      -- AQI category code
    category_name VARCHAR(100) NOT NULL,            -- AQI category name
    min_aqi_value INT NOT NULL,                     -- Minimum AQI value for this category
    max_aqi_value INT NOT NULL,                     -- Maximum AQI value for this category
    health_message VARCHAR(255),                     -- Health advisory message
    color_code VARCHAR(20),                         -- Color code for visualization (Green, Yellow, etc.)
    created_date DATETIME2 DEFAULT GETDATE()      -- Record creation timestamp
);

-- Create indexes for lookup_aqi_category
CREATE INDEX idx_category_code ON lookup_aqi_category(category_code);
CREATE INDEX idx_aqi_range ON lookup_aqi_category(min_aqi_value, max_aqi_value);
GO

-- ============================================================================
-- Step 3: Create Fact Tables (Transactional Tables)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Fact Table: fact_weather_observations
-- Description: Fact table storing daily/hourly weather observations (transactional)
--              This table stores measurements and references dimension tables
-- ----------------------------------------------------------------------------
CREATE TABLE fact_weather_observations (
    weather_observation_id BIGINT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for weather observation
    location_id INT NOT NULL,                                 -- Foreign key to dim_location
    date_id INT NOT NULL,                                     -- Foreign key to dim_date
    temperature_2m DECIMAL(6, 2),                            -- Temperature at 2 meters (°C)
    relative_humidity_2m DECIMAL(5, 2),                      -- Relative humidity at 2 meters (%)
    rain DECIMAL(8, 4),                                       -- Rainfall amount (mm)
    wind_speed_10m DECIMAL(6, 2),                            -- Wind speed at 10 meters (m/s)
    wind_direction_10m DECIMAL(6, 2),                        -- Wind direction at 10 meters (degrees)
    soil_temperature_0_to_7cm DECIMAL(6, 2),                -- Soil temperature 0-7cm depth (°C)
    soil_moisture_0_to_7cm DECIMAL(6, 4),                    -- Soil moisture 0-7cm depth (m³/m³)
    observation_timestamp DATETIME2 NOT NULL,                -- Timestamp of the observation
    data_source VARCHAR(50) DEFAULT 'WeatherAPI',           -- Data source identifier
    created_date DATETIME2 DEFAULT GETDATE(),                -- Record creation timestamp
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE,
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE
);

-- Create indexes for fact_weather_observations
CREATE INDEX idx_location_date ON fact_weather_observations(location_id, date_id);
CREATE INDEX idx_observation_timestamp ON fact_weather_observations(observation_timestamp);
CREATE INDEX idx_date_id ON fact_weather_observations(date_id);
GO

-- ----------------------------------------------------------------------------
-- Fact Table: fact_aqi_measurements
-- Description: Fact table storing air quality index measurements (transactional)
--              This table stores pollutant measurements and references dimension tables
-- ----------------------------------------------------------------------------
CREATE TABLE fact_aqi_measurements (
    aqi_measurement_id BIGINT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for AQI measurement
    location_id INT NOT NULL,                            -- Foreign key to dim_location
    date_id INT NOT NULL,                                -- Foreign key to dim_date
    pollutant_id INT NOT NULL,                           -- Foreign key to dim_pollutant_type
    aqi_category_id INT,                                 -- Foreign key to lookup_aqi_category (optional - for categorization)
    pollutant_concentration DECIMAL(10, 4),              -- Concentration value of the pollutant
    aqi_value DECIMAL(6, 2),                             -- Air Quality Index value (0-500)
    measurement_timestamp DATETIME2 NOT NULL,            -- Timestamp of the measurement
    data_source VARCHAR(50) DEFAULT 'EPA',              -- Data source identifier
    is_primary_pollutant BIT DEFAULT 0,                  -- Flag indicating if this is the primary pollutant
    created_date DATETIME2 DEFAULT GETDATE(),            -- Record creation timestamp
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE,
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE,
    FOREIGN KEY (pollutant_id) REFERENCES dim_pollutant_type(pollutant_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE,
    FOREIGN KEY (aqi_category_id) REFERENCES lookup_aqi_category(aqi_category_id) 
        ON DELETE NO ACTION ON UPDATE CASCADE
);

-- Create indexes for fact_aqi_measurements
CREATE INDEX idx_location_date_pollutant ON fact_aqi_measurements(location_id, date_id, pollutant_id);
CREATE INDEX idx_measurement_timestamp ON fact_aqi_measurements(measurement_timestamp);
CREATE INDEX idx_aqi_value ON fact_aqi_measurements(aqi_value);
CREATE INDEX idx_date_id ON fact_aqi_measurements(date_id);
CREATE INDEX idx_aqi_category_id ON fact_aqi_measurements(aqi_category_id);
GO

-- ============================================================================
-- Step 4: Create Audit Table
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Audit Table: audit_aqi_category
-- Description: Audit trail table that tracks all changes (INSERT, UPDATE, DELETE)
--              made to the lookup_aqi_category table (required by project specifications)
-- ----------------------------------------------------------------------------
CREATE TABLE audit_aqi_category (
    audit_id BIGINT IDENTITY(1,1) PRIMARY KEY,  -- Primary key for audit record
    aqi_category_id INT,                         -- ID of the category being changed (from lookup_aqi_category)
    category_code VARCHAR(20),                   -- Category code
    category_name VARCHAR(100),                  -- Category name
    min_aqi_value INT,                           -- Minimum AQI value
    max_aqi_value INT,                           -- Maximum AQI value
    health_message VARCHAR(255),                 -- Health message
    color_code VARCHAR(20),                      -- Color code
    operation_type VARCHAR(10) NOT NULL,         -- Type of operation: INSERT, UPDATE, or DELETE
    changed_by VARCHAR(100) DEFAULT SYSTEM_USER, -- User who made the change
    change_timestamp DATETIME2 DEFAULT GETDATE(), -- Timestamp when the change occurred
    old_values VARCHAR(MAX),                     -- JSON or text representation of old values (for UPDATE operations)
    -- Note: FK intentionally omitted to preserve audit records even if original record is deleted
    -- FOREIGN KEY (aqi_category_id) REFERENCES lookup_aqi_category(aqi_category_id)
);

-- Create indexes for audit_aqi_category
CREATE INDEX idx_operation_type ON audit_aqi_category(operation_type);
CREATE INDEX idx_change_timestamp ON audit_aqi_category(change_timestamp);
CREATE INDEX idx_aqi_category_id ON audit_aqi_category(aqi_category_id);
GO

-- ============================================================================
-- End of Table Creation Script
-- ============================================================================
-- Total Tables Created: 7
--   - Dimension Tables: 3 (dim_location, dim_date, dim_pollutant_type)
--   - Lookup Table: 1 (lookup_aqi_category) - Required for audit demonstration
--   - Fact Tables: 2 (fact_weather_observations, fact_aqi_measurements)
--   - Audit Table: 1 (audit_aqi_category) - Required by project specifications
-- ============================================================================