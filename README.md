# 🌤️ US Weather and Air Quality Database

> A comprehensive data warehouse system for storing and analyzing US weather and air quality data using a star schema design pattern.

## 📋 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Database Schema](#-database-schema)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Setup Instructions](#-setup-instructions)
- [Usage](#-usage)
- [Database Components](#-database-components)
- [Project Requirements](#-project-requirements)
- [Contributors](#-contributors)
- [License](#-license)

## 🎯 Overview

This project implements a **star schema data warehouse** for analyzing weather patterns and air quality indices across the United States. The database is designed to support complex analytical queries, trend analysis, and data-driven decision making for environmental monitoring and public health applications.

### Key Capabilities

- **Geographic Analysis**: Track weather and air quality by US states and regions
- **Temporal Analysis**: Analyze trends across seasons, quarters, and years
- **Pollutant Monitoring**: Track multiple air pollutants (PM2.5, O3, NO2, CO, etc.)
- **Health Impact Assessment**: Categorize air quality using EPA AQI standards
- **Audit Trail**: Complete change tracking for data integrity
- **Advanced Queries**: Views, stored procedures, and user-defined functions

## ✨ Features

### Database Design
- ✅ **Star Schema Architecture** - Optimized for analytical queries
- ✅ **7 Tables** - 3 dimension tables, 1 lookup table, 2 fact tables, 1 audit table
- ✅ **Comprehensive Indexing** - Performance-optimized indexes on key columns
- ✅ **Referential Integrity** - Foreign key constraints with cascade updates

### Data Management
- ✅ **Data Population** - Sample data for all tables (10+ rows in dimensions, 20-50 in facts)
- ✅ **Audit System** - Automatic tracking of INSERT, UPDATE, DELETE operations
- ✅ **Data Validation** - Constraints and data type enforcement

### Advanced Database Objects
- ✅ **3 Views** - Pre-defined queries with JOINs and WHERE clauses
- ✅ **1 Stored Procedure** - Parameterized queries for location-based AQI analysis
- ✅ **1 User-Defined Function** - AQI category classification
- ✅ **1 Cursor** - Row-by-row processing demonstration

## 🗄️ Database Schema

### Star Schema Structure

```
                    ┌─────────────────┐
                    │ dim_location    │
                    │ (State Info)    │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
┌───────▼────────┐   ┌───────▼────────┐   ┌───────▼────────┐
│ dim_date       │   │ dim_pollutant  │   │ lookup_aqi_    │
│ (Time Dim)     │   │ _type          │   │ category       │
└───────┬────────┘   └───────┬────────┘   └───────┬────────┘
        │                    │                    │
        │                    │                    │
┌───────▼────────────────────┼────────────────────▼────────┐
│     fact_weather_observations                            │
│     fact_aqi_measurements                                │
│     (Fact Tables - Transactional Data)                   │
└──────────────────────────────────────────────────────────┘
```

### Tables Overview

| Table Name | Type | Description | Rows |
|------------|------|-------------|------|
| `dim_location` | Dimension | US state locations with regions | 10 |
| `dim_date` | Dimension | Calendar attributes (season, quarter, etc.) | 10 |
| `dim_pollutant_type` | Dimension | Air pollutant types (PM2.5, O3, etc.) | 10 |
| `lookup_aqi_category` | Lookup | AQI categories (Good, Moderate, Unhealthy, etc.) | 6 |
| `fact_weather_observations` | Fact | Weather measurements (temperature, humidity, etc.) | 30+ |
| `fact_aqi_measurements` | Fact | Air quality index measurements | 30+ |
| `audit_aqi_category` | Audit | Change tracking for lookup table | Variable |

## 🛠️ Tech Stack

- **Database System**: Microsoft SQL Server 2022
- **SQL Version**: T-SQL (Transact-SQL)
- **Design Pattern**: Star Schema (Data Warehouse)
- **Development Tools**: SQL Server Management Studio (SSMS) / Azure Data Studio

## 📁 Project Structure

```
us-weather-aqi-database/
├── README.md                          # This file
├── .gitignore                         # Git ignore rules
│
├── sql/                               # SQL Scripts
│   ├── 01_create_database_and_tables.sql
│   ├── 02_create_audit_triggers.sql
│   ├── 03_populate_tables.sql
│   ├── 04_create_views.sql
│   ├── 05_create_udf.sql
│   ├── 06_create_stored_procedure.sql
│   ├── 07_create_cursor.sql
│   ├── 08_test_audit_functionality.sql
│   ├── 09_test_views.sql
│   ├── 10_test_stored_procedure_udf.sql
│   ├── 11_test_cursor.sql
│   ├── delete_all_data.sql
│   ├── drop_views.sql
│   ├── drop_udf.sql
│   ├── drop_stored_procedure.sql
│   ├── drop_audit_triggers.sql
│   └── drop_cursor.sql
│
├── docs/                              # Documentation
│   ├── ER_Diagram.md                 # Entity Relationship Diagram
│   └── Project_Summary.docx            # Detailed project summary
│
└── dataset/                           # Sample Data
    ├── aqi_data.csv                  # Air Quality Index data
    └── weather_data.csv              # Weather observation data
```

## 🚀 Setup Instructions

### Prerequisites

- Microsoft SQL Server 2019 or later (or SQL Server Express)
- SQL Server Management Studio (SSMS) or Azure Data Studio
- Windows, macOS, or Linux (with SQL Server support)

### Installation Steps

1. **Clone the Repository**
   ```bash
   git clone https://github.com/taljindergill78/us-weather-aqi-database.git
   cd us-weather-aqi-database
   ```

2. **Connect to SQL Server**
   - Open SQL Server Management Studio
   - Connect to your SQL Server instance

3. **Execute Scripts in Order**
   ```sql
   -- Step 1: Create database and tables
   -- Run: sql/01_create_database_and_tables.sql
   
   -- Step 2: Create audit triggers
   -- Run: sql/02_create_audit_triggers.sql
   
   -- Step 3: Populate tables with data
   -- Run: sql/03_populate_tables.sql
   
   -- Step 4: Create views
   -- Run: sql/04_create_views.sql
   
   -- Step 5: Create UDF
   -- Run: sql/05_create_udf.sql
   
   -- Step 6: Create stored procedure
   -- Run: sql/06_create_stored_procedure.sql
   
   -- Step 7: Create cursor
   -- Run: sql/07_create_cursor.sql
   ```

4. **Verify Installation**
   ```sql
   -- Check database exists
   SELECT name FROM sys.databases WHERE name = 'TeamWeatherAQI_DB';
   
   -- Check table counts
   SELECT 
       'dim_location' AS TableName, COUNT(*) AS RecordCount 
   FROM dim_location
   UNION ALL
   SELECT 'fact_aqi_measurements', COUNT(*) FROM fact_aqi_measurements;
   ```

## 💻 Usage

### Query Examples

#### 1. View Weather Data by State
```sql
SELECT * FROM vw_weather_by_state 
WHERE state_code = 'CA' 
ORDER BY observation_timestamp DESC;
```

#### 2. Find Unhealthy Air Quality
```sql
SELECT * FROM vw_unhealthy_aqi_measurements 
ORDER BY aqi_value DESC;
```

#### 3. Get Average AQI by Location
```sql
EXEC sp_GetAverageAQIByLocation 
    @StateCode = 'CA',
    @StartDate = '2023-10-13',
    @EndDate = '2023-10-20';
```

#### 4. Categorize AQI Values
```sql
SELECT 
    aqi_value,
    dbo.fn_GetAQICategoryName(aqi_value) AS category
FROM fact_aqi_measurements
WHERE aqi_value IS NOT NULL;
```

### Testing

Run test scripts to verify functionality:

```sql
-- Test audit functionality
-- Run: sql/08_test_audit_functionality.sql

-- Test views
-- Run: sql/09_test_views.sql

-- Test stored procedure and UDF
-- Run: sql/10_test_stored_procedure_udf.sql

-- Test cursor
-- Run: sql/11_test_cursor.sql
```

## 🗂️ Database Components

### Views

1. **`vw_weather_by_state`**
   - Displays weather observations with location details
   - Filters: Major states (CA, TX, NY, FL, AZ) and year >= 2023
   - JOINs: `fact_weather_observations` → `dim_location` → `dim_date`

2. **`vw_unhealthy_aqi_measurements`**
   - Shows AQI measurements above 100 (unhealthy levels)
   - Filters: AQI > 100 and primary pollutants only
   - JOINs: `fact_aqi_measurements` → `dim_location` → `dim_date` → `dim_pollutant_type` → `lookup_aqi_category`

3. **`vw_aqi_summary_by_location_season`**
   - Aggregated AQI summary by location and season
   - Filters: West/South regions, year >= 2023
   - Aggregations: COUNT, AVG, MIN, MAX

### Stored Procedure

**`sp_GetAverageAQIByLocation`**
- Calculates average AQI for a specific location within a date range
- Parameters: `@StateCode`, `@StartDate`, `@EndDate`
- Returns: Location details, measurement counts, average/min/max AQI

### User-Defined Function

**`fn_GetAQICategoryName`**
- Returns AQI category name based on AQI value
- Categories: Good (0-50), Moderate (51-100), Unhealthy for Sensitive Groups (101-150), Unhealthy (151-200), Very Unhealthy (201-300), Hazardous (301-500)
- Can be used in SELECT, WHERE, and ORDER BY clauses

### Cursor

**`crs_UpdateAQICategory`**
- Updates `aqi_category_id` in `fact_aqi_measurements` based on AQI value ranges
- Demonstrates row-by-row processing
- Processes records without assigned category IDs

### Audit System

**Triggers on `lookup_aqi_category`:**
- `trg_lookup_aqi_category_INSERT` - Tracks new category insertions
- `trg_lookup_aqi_category_UPDATE` - Tracks updates with old values
- `trg_lookup_aqi_category_DELETE` - Tracks category deletions

All changes are automatically logged in `audit_aqi_category` table with timestamps and user information.

## 📊 Project Requirements

This project fulfills all requirements for **IFT 530 - Advanced Database Management Systems**:

| Requirement | Status | Details |
|------------|--------|---------|
| Create tables using SQL script | ✅ | 7 tables with proper constraints and indexes |
| Generate ERD diagram | ✅ | ER diagram included in `docs/ER_Diagram.md` |
| Populate tables | ✅ | 10 rows in dimensions, 20-50 rows in fact tables |
| Create three queries and convert to views | ✅ | 3 views with JOINs and WHERE clauses |
| Create audit table and demonstrate functionality | ✅ | Audit table with INSERT/UPDATE/DELETE triggers |
| Demonstrate stored procedures and UDFs | ✅ | 1 stored procedure + 1 UDF with CREATE/DROP scripts |
| Demonstrate cursor | ✅ | 1 cursor with CREATE/DROP demonstration |
| Follow documentation standards | ✅ | Header comments and inline documentation throughout |

## 👥 Contributors

- **Taljinder Singh** - [GitHub](https://github.com/taljindergill78) | [LinkedIn](https://www.linkedin.com/in/taljinder-singh78)

## 🔗 Related Links

- [SQL Server Documentation](https://docs.microsoft.com/en-us/sql/)
- [Star Schema Design](https://en.wikipedia.org/wiki/Star_schema)
- [EPA Air Quality Index](https://www.airnow.gov/aqi/aqi-basics/)

## 📝 Notes

- Database name: `TeamWeatherAQI_DB` (for GitHub repo)
- All scripts are tested and verified on SQL Server 2022
- Sample data is provided for demonstration purposes
- For production use, replace sample data with real-world datasets

---

**⭐ If you find this project helpful, please consider giving it a star!**