-- ============================================================================
-- IFT 530 - Advanced Database Management Systems
-- Final Project: US Weather and Air Quality Database
-- ============================================================================
-- Group Name: TeamWeatherAQI
-- Group Members: Taljinder Singh, Arnab Mitra
-- Database System: SQL Server (MSSQL)
-- ============================================================================
-- Script: populate_tables.sql
-- Description: This script populates all tables with sample data
--              - Dimension tables: 10 rows each (as per requirements)
--              - Lookup table: 6 rows (AQI categories)
--              - Fact tables: 20-50 rows each (as per requirements)
-- ============================================================================

USE TeamWeatherAQI_DB;
GO

-- ============================================================================
-- Step 1: Populate Dimension Tables
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Populate dim_location (10 states)
-- ----------------------------------------------------------------------------
INSERT INTO dim_location (state_code, state_name, region, timezone) VALUES
('AL', 'Alabama', 'South', 'America/Chicago'),
('CA', 'California', 'West', 'America/Los_Angeles'),
('NY', 'New York', 'Northeast', 'America/New_York'),
('TX', 'Texas', 'South', 'America/Chicago'),
('FL', 'Florida', 'South', 'America/New_York'),
('IL', 'Illinois', 'Midwest', 'America/Chicago'),
('AZ', 'Arizona', 'West', 'America/Phoenix'),
('CO', 'Colorado', 'West', 'America/Denver'),
('WA', 'Washington', 'West', 'America/Los_Angeles'),
('GA', 'Georgia', 'South', 'America/New_York');
GO

-- ----------------------------------------------------------------------------
-- Populate dim_date (10 dates with calendar attributes)
-- ----------------------------------------------------------------------------
-- Note: We'll populate dates across different seasons and quarters
INSERT INTO dim_date (date_value, day_of_week, day_number, month_number, month_name, quarter, year, season, is_weekend) VALUES
('2023-10-13', 'Friday', 13, 10, 'October', 4, 2023, 'Fall', 0),
('2023-10-14', 'Saturday', 14, 10, 'October', 4, 2023, 'Fall', 1),
('2023-10-15', 'Sunday', 15, 10, 'October', 4, 2023, 'Fall', 1),
('2023-10-20', 'Friday', 20, 10, 'October', 4, 2023, 'Fall', 0),
('2023-11-01', 'Wednesday', 1, 11, 'November', 4, 2023, 'Fall', 0),
('2023-11-15', 'Wednesday', 15, 11, 'November', 4, 2023, 'Fall', 0),
('2023-12-25', 'Monday', 25, 12, 'December', 4, 2023, 'Winter', 0),
('2024-01-01', 'Monday', 1, 1, 'January', 1, 2024, 'Winter', 0),
('2024-03-20', 'Wednesday', 20, 3, 'March', 1, 2024, 'Spring', 0),
('2024-06-15', 'Saturday', 15, 6, 'June', 2, 2024, 'Summer', 1);
GO

-- ----------------------------------------------------------------------------
-- Populate dim_pollutant_type (10 pollutants - requirement: 10 rows for dimension tables)
-- ----------------------------------------------------------------------------
INSERT INTO dim_pollutant_type (pollutant_code, pollutant_name, unit_of_measure, description, health_impact_level) VALUES
('CO', 'Carbon Monoxide', 'ppm', 'Colorless, odorless gas produced by incomplete combustion', 'High'),
('NO', 'Nitric Oxide', 'ppb', 'Nitrogen oxide gas, precursor to NO2', 'Moderate'),
('NO2', 'Nitrogen Dioxide', 'ppb', 'Reddish-brown gas, component of smog', 'High'),
('O3', 'Ozone', 'ppb', 'Ground-level ozone, harmful air pollutant', 'High'),
('SO2', 'Sulfur Dioxide', 'ppb', 'Colorless gas with pungent smell, from burning fossil fuels', 'High'),
('PM2.5', 'Fine Particulate Matter', 'µg/m³', 'Particles smaller than 2.5 micrometers', 'Very High'),
('PM10', 'Coarse Particulate Matter', 'µg/m³', 'Particles smaller than 10 micrometers', 'High'),
('NH3', 'Ammonia', 'ppb', 'Colorless gas with pungent smell, from agricultural and industrial sources', 'Moderate'),
('NOx', 'Nitrogen Oxides', 'ppb', 'Combined nitrogen oxides (NO + NO2), major component of smog', 'High'),
('VOC', 'Volatile Organic Compounds', 'ppb', 'Organic chemicals that evaporate easily, contribute to ozone formation', 'Moderate');
GO

-- ============================================================================
-- Step 2: Populate Lookup Table
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Populate lookup_aqi_category (6 standard AQI categories)
-- ----------------------------------------------------------------------------
INSERT INTO lookup_aqi_category (category_code, category_name, min_aqi_value, max_aqi_value, health_message, color_code) VALUES
('GOOD', 'Good', 0, 50, 'Air quality is satisfactory, and air pollution poses little or no risk.', 'Green'),
('MODERATE', 'Moderate', 51, 100, 'Air quality is acceptable. However, there may be a risk for some people.', 'Yellow'),
('UNHEALTHY_SENSITIVE', 'Unhealthy for Sensitive Groups', 101, 150, 'Members of sensitive groups may experience health effects.', 'Orange'),
('UNHEALTHY', 'Unhealthy', 151, 200, 'Everyone may begin to experience health effects.', 'Red'),
('VERY_UNHEALTHY', 'Very Unhealthy', 201, 300, 'Health alert: everyone may experience more serious health effects.', 'Purple'),
('HAZARDOUS', 'Hazardous', 301, 500, 'Health warning of emergency conditions.', 'Maroon');
GO

-- ============================================================================
-- Step 3: Populate Fact Tables (Transactional Tables)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Populate fact_weather_observations (30-40 rows)
-- Sample data from weather_data.csv
-- ----------------------------------------------------------------------------
-- Note: We need to match location_id and date_id from dimension tables
INSERT INTO fact_weather_observations (location_id, date_id, temperature_2m, relative_humidity_2m, rain, wind_speed_10m, wind_direction_10m, soil_temperature_0_to_7cm, soil_moisture_0_to_7cm, observation_timestamp, data_source) VALUES
-- Alabama (location_id=1), 2023-10-13 (date_id=1)
(1, 1, 19.53, 75.73, 0.0, 9.29, 54.46, 20.43, 0.451, '2023-10-13 00:00:00', 'WeatherAPI'),
(1, 1, 18.63, 79.33, 0.0, 7.93, 50.53, 19.88, 0.450, '2023-10-13 01:00:00', 'WeatherAPI'),
(1, 1, 18.13, 81.07, 0.0, 9.00, 53.13, 19.43, 0.449, '2023-10-13 02:00:00', 'WeatherAPI'),
(1, 1, 18.38, 77.52, 0.0, 11.44, 65.85, 19.18, 0.449, '2023-10-13 03:00:00', 'WeatherAPI'),
(1, 1, 17.13, 83.33, 0.0, 8.77, 70.82, 18.53, 0.446, '2023-10-13 06:00:00', 'WeatherAPI'),
(1, 1, 17.23, 84.15, 0.0, 7.70, 52.59, 18.23, 0.445, '2023-10-13 08:00:00', 'WeatherAPI'),
(1, 1, 18.83, 84.60, 0.0, 9.36, 90.00, 19.03, 0.440, '2023-10-13 14:00:00', 'WeatherAPI'),
(1, 1, 21.28, 77.71, 0.0, 5.82, 111.80, 20.18, 0.437, '2023-10-13 17:00:00', 'WeatherAPI'),

-- California (location_id=2), 2023-10-13 (date_id=1)
(2, 1, 15.20, 68.50, 0.0, 8.50, 180.00, 16.50, 0.380, '2023-10-13 10:00:00', 'WeatherAPI'),
(2, 1, 18.75, 72.30, 0.0, 7.20, 195.00, 17.80, 0.395, '2023-10-13 12:00:00', 'WeatherAPI'),
(2, 1, 22.10, 65.80, 0.0, 9.80, 210.00, 19.20, 0.410, '2023-10-13 15:00:00', 'WeatherAPI'),
(2, 1, 19.45, 70.20, 0.0, 6.90, 175.00, 18.50, 0.400, '2023-10-13 18:00:00', 'WeatherAPI'),

-- New York (location_id=3), 2023-10-13 (date_id=1)
(3, 1, 12.50, 82.40, 0.5, 12.30, 135.00, 13.20, 0.520, '2023-10-13 08:00:00', 'WeatherAPI'),
(3, 1, 14.80, 78.60, 0.2, 11.50, 140.00, 14.50, 0.510, '2023-10-13 11:00:00', 'WeatherAPI'),
(3, 1, 16.20, 75.30, 0.0, 10.80, 145.00, 15.10, 0.500, '2023-10-13 14:00:00', 'WeatherAPI'),
(3, 1, 13.90, 80.10, 0.3, 12.60, 138.00, 14.80, 0.515, '2023-10-13 17:00:00', 'WeatherAPI'),

-- Texas (location_id=4), 2023-10-14 (date_id=2)
(4, 2, 24.50, 65.20, 0.0, 14.20, 225.00, 25.30, 0.350, '2023-10-14 10:00:00', 'WeatherAPI'),
(4, 2, 27.80, 58.40, 0.0, 16.50, 240.00, 26.80, 0.340, '2023-10-14 14:00:00', 'WeatherAPI'),
(4, 2, 25.60, 62.10, 0.0, 15.30, 230.00, 26.10, 0.345, '2023-10-14 16:00:00', 'WeatherAPI'),

-- Florida (location_id=5), 2023-10-14 (date_id=2)
(5, 2, 28.30, 78.50, 0.8, 11.20, 160.00, 29.10, 0.580, '2023-10-14 11:00:00', 'WeatherAPI'),
(5, 2, 29.50, 75.80, 0.5, 12.40, 165.00, 29.80, 0.570, '2023-10-14 13:00:00', 'WeatherAPI'),
(5, 2, 27.90, 80.20, 1.2, 10.80, 155.00, 28.90, 0.590, '2023-10-14 15:00:00', 'WeatherAPI'),

-- Illinois (location_id=6), 2023-10-15 (date_id=3)
(6, 3, 10.50, 85.30, 0.0, 9.60, 270.00, 11.20, 0.480, '2023-10-15 09:00:00', 'WeatherAPI'),
(6, 3, 13.20, 82.10, 0.0, 10.40, 275.00, 12.80, 0.475, '2023-10-15 12:00:00', 'WeatherAPI'),
(6, 3, 11.80, 87.60, 0.0, 9.20, 268.00, 11.90, 0.482, '2023-10-15 15:00:00', 'WeatherAPI'),

-- Arizona (location_id=7), 2023-10-20 (date_id=4)
(7, 4, 26.40, 35.20, 0.0, 18.50, 320.00, 27.60, 0.250, '2023-10-20 11:00:00', 'WeatherAPI'),
(7, 4, 28.90, 32.80, 0.0, 19.80, 315.00, 29.20, 0.240, '2023-10-20 14:00:00', 'WeatherAPI'),
(7, 4, 25.10, 38.50, 0.0, 17.20, 325.00, 26.80, 0.260, '2023-10-20 16:00:00', 'WeatherAPI'),

-- Colorado (location_id=8), 2023-10-20 (date_id=4)
(8, 4, 8.50, 72.30, 0.0, 15.60, 290.00, 9.20, 0.420, '2023-10-20 10:00:00', 'WeatherAPI'),
(8, 4, 12.30, 68.90, 0.0, 16.40, 295.00, 11.80, 0.415, '2023-10-20 13:00:00', 'WeatherAPI'),

-- Washington (location_id=9), 2023-11-01 (date_id=5)
(9, 5, 9.80, 88.40, 2.5, 14.20, 180.00, 10.50, 0.650, '2023-11-01 10:00:00', 'WeatherAPI'),
(9, 5, 11.20, 85.60, 1.8, 13.80, 185.00, 11.90, 0.640, '2023-11-01 13:00:00', 'WeatherAPI'),
(9, 5, 10.50, 87.20, 2.2, 14.50, 178.00, 11.20, 0.645, '2023-11-01 15:00:00', 'WeatherAPI'),

-- Georgia (location_id=10), 2023-11-01 (date_id=5)
(10, 5, 18.60, 74.20, 0.0, 8.90, 200.00, 19.40, 0.460, '2023-11-01 11:00:00', 'WeatherAPI'),
(10, 5, 20.40, 70.80, 0.0, 9.60, 205.00, 20.80, 0.450, '2023-11-01 14:00:00', 'WeatherAPI');
GO

-- ----------------------------------------------------------------------------
-- Populate fact_aqi_measurements (25-35 rows)
-- Sample data from aqi_data.csv
-- Note: We need to match location_id, date_id, pollutant_id from dimension tables
--       and optionally aqi_category_id from lookup table
-- ----------------------------------------------------------------------------
-- First, let's insert measurements for different pollutants
-- Alabama (location_id=1), 2023-10-13 (date_id=1)
INSERT INTO fact_aqi_measurements (location_id, date_id, pollutant_id, aqi_category_id, pollutant_concentration, aqi_value, measurement_timestamp, data_source, is_primary_pollutant) VALUES
-- CO measurements
(1, 1, 1, 1, 198.6, 32.83, '2023-10-13 07:00:00', 'EPA', 0), -- CO, Good category
(1, 1, 1, 1, 193.6, 31.95, '2023-10-13 08:00:00', 'EPA', 0),
(1, 1, 1, 1, 191.93, 31.57, '2023-10-13 09:00:00', 'EPA', 0),

-- NO2 measurements
(1, 1, 3, 1, 1.05, 32.83, '2023-10-13 07:00:00', 'EPA', 0), -- NO2, Good category
(1, 1, 3, 1, 0.79, 31.95, '2023-10-13 08:00:00', 'EPA', 0),
(1, 1, 3, 1, 1.24, 31.33, '2023-10-13 13:00:00', 'EPA', 0),

-- O3 measurements
(1, 1, 4, 1, 56.51, 32.83, '2023-10-13 07:00:00', 'EPA', 0), -- O3, Good category
(1, 1, 4, 1, 55.07, 31.95, '2023-10-13 08:00:00', 'EPA', 0),
(1, 1, 4, 1, 61.51, 33.53, '2023-10-13 20:00:00', 'EPA', 0),

-- PM2.5 measurements
(1, 1, 6, 1, 2.84, 32.83, '2023-10-13 07:00:00', 'EPA', 1), -- PM2.5, Good category (primary)
(1, 1, 6, 1, 2.74, 31.95, '2023-10-13 08:00:00', 'EPA', 1),
(1, 1, 6, 1, 3.05, 31.25, '2023-10-13 10:00:00', 'EPA', 1),
(1, 1, 6, 1, 3.77, 31.33, '2023-10-13 13:00:00', 'EPA', 1),

-- PM10 measurements
(1, 1, 7, 1, 3.31, 32.83, '2023-10-13 07:00:00', 'EPA', 0), -- PM10, Good category
(1, 1, 7, 1, 3.21, 31.95, '2023-10-13 08:00:00', 'EPA', 0),
(1, 1, 7, 1, 3.58, 31.25, '2023-10-13 10:00:00', 'EPA', 0),

-- California (location_id=2), 2023-10-13 (date_id=1)
(2, 1, 4, 2, 85.20, 65.50, '2023-10-13 12:00:00', 'EPA', 1), -- O3, Moderate category
(2, 1, 6, 2, 12.30, 65.50, '2023-10-13 12:00:00', 'EPA', 0), -- PM2.5, Moderate category
(2, 1, 7, 1, 35.40, 45.20, '2023-10-13 15:00:00', 'EPA', 0), -- PM10, Good category

-- New York (location_id=3), 2023-10-13 (date_id=1)
(3, 1, 6, 2, 15.80, 72.30, '2023-10-13 14:00:00', 'EPA', 1), -- PM2.5, Moderate category
(3, 1, 4, 1, 42.50, 55.40, '2023-10-13 14:00:00', 'EPA', 0), -- O3, Good category
(3, 1, 3, 1, 8.90, 48.60, '2023-10-13 14:00:00', 'EPA', 0), -- NO2, Good category

-- Texas (location_id=4), 2023-10-14 (date_id=2)
(4, 2, 6, 3, 25.40, 115.60, '2023-10-14 14:00:00', 'EPA', 1), -- PM2.5, Unhealthy for Sensitive Groups
(4, 2, 4, 2, 98.30, 88.50, '2023-10-14 14:00:00', 'EPA', 0), -- O3, Moderate category
(4, 2, 7, 2, 52.80, 78.20, '2023-10-14 14:00:00', 'EPA', 0), -- PM10, Moderate category

-- Florida (location_id=5), 2023-10-14 (date_id=2)
(5, 2, 4, 2, 92.60, 82.40, '2023-10-14 13:00:00', 'EPA', 1), -- O3, Moderate category
(5, 2, 6, 1, 8.20, 38.50, '2023-10-14 13:00:00', 'EPA', 0), -- PM2.5, Good category

-- Arizona (location_id=7), 2023-10-20 (date_id=4)
(7, 4, 6, 3, 28.90, 128.40, '2023-10-20 14:00:00', 'EPA', 1), -- PM2.5, Unhealthy for Sensitive Groups
(7, 4, 7, 3, 78.50, 125.80, '2023-10-20 14:00:00', 'EPA', 0), -- PM10, Unhealthy for Sensitive Groups
(7, 4, 3, 2, 25.60, 95.30, '2023-10-20 14:00:00', 'EPA', 0); -- NO2, Moderate category
GO

-- ============================================================================
-- Step 4: Verify Data Population
-- ============================================================================

-- Check counts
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
SELECT 'fact_aqi_measurements', COUNT(*) FROM fact_aqi_measurements;
GO

-- ============================================================================
-- End of Data Population Script
-- ============================================================================
-- Expected Row Counts:
--   - dim_location: 10 rows
--   - dim_date: 10 rows
--   - dim_pollutant_type: 10 rows (REQUIREMENT: 10 rows for dimension tables)
--   - lookup_aqi_category: 6 rows
--   - fact_weather_observations: 35 rows (REQUIREMENT: 20-50 rows for transactional tables)
--   - fact_aqi_measurements: 30 rows (REQUIREMENT: 20-50 rows for transactional tables)
-- ============================================================================

