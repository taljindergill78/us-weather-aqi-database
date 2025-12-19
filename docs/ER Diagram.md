erDiagram
      
"dbo.dim_location" {
    int location_id "PK"
          varchar(2) state_code ""
          varchar(50) state_name ""
          varchar(50) region ""
          varchar(50) timezone ""
          datetime2 created_date ""
          
}
"dbo.dim_date" {
    int date_id "PK"
          date date_value ""
          varchar(10) day_of_week ""
          int day_number ""
          int month_number ""
          varchar(10) month_name ""
          int quarter ""
          int year ""
          varchar(10) season ""
          bit is_weekend ""
          datetime2 created_date ""
          
}
"dbo.dim_pollutant_type" {
    int pollutant_id "PK"
          varchar(10) pollutant_code ""
          varchar(100) pollutant_name ""
          varchar(20) unit_of_measure ""
          varchar(255) description ""
          varchar(50) health_impact_level ""
          datetime2 created_date ""
          
}
"dbo.lookup_aqi_category" {
    int aqi_category_id "PK"
          varchar(20) category_code ""
          varchar(100) category_name ""
          int min_aqi_value ""
          int max_aqi_value ""
          varchar(255) health_message ""
          varchar(20) color_code ""
          datetime2 created_date ""
          
}
"dbo.fact_weather_observations" {
    bigint weather_observation_id "PK"
          int location_id "FK"
          int date_id "FK"
          decimal temperature_2m ""
          decimal relative_humidity_2m ""
          decimal rain ""
          decimal wind_speed_10m ""
          decimal wind_direction_10m ""
          decimal soil_temperature_0_to_7cm ""
          decimal soil_moisture_0_to_7cm ""
          datetime2 observation_timestamp ""
          varchar(50) data_source ""
          datetime2 created_date ""
          
}
"dbo.audit_aqi_category" {
    bigint audit_id "PK"
          int aqi_category_id ""
          varchar(20) category_code ""
          varchar(100) category_name ""
          int min_aqi_value ""
          int max_aqi_value ""
          varchar(255) health_message ""
          varchar(20) color_code ""
          varchar(10) operation_type ""
          varchar(100) changed_by ""
          datetime2 change_timestamp ""
          varchar(-1) old_values ""
          
}
"dbo.fact_aqi_measurements" {
    bigint aqi_measurement_id "PK"
          int location_id "FK"
          int date_id "FK"
          int pollutant_id "FK"
          int aqi_category_id "FK"
          decimal pollutant_concentration ""
          decimal aqi_value ""
          datetime2 measurement_timestamp ""
          varchar(50) data_source ""
          bit is_primary_pollutant ""
          datetime2 created_date ""
          
}
      "dbo.fact_weather_observations" ||--|{ "dbo.dim_location": "location_id"
"dbo.fact_weather_observations" ||--|{ "dbo.dim_date": "date_id"
"dbo.fact_aqi_measurements" ||--|{ "dbo.dim_location": "location_id"
"dbo.fact_aqi_measurements" ||--|{ "dbo.dim_date": "date_id"
"dbo.fact_aqi_measurements" ||--|{ "dbo.dim_pollutant_type": "pollutant_id"
"dbo.fact_aqi_measurements" |o--|{ "dbo.lookup_aqi_category": "aqi_category_id"
