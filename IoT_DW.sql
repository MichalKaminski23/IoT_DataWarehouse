IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'IoT_DW')
    CREATE DATABASE IoT_DW;
GO

USE IoT_DW;
GO

IF OBJECT_ID('dw.fact_measurement','U') IS NOT NULL
BEGIN
  ALTER TABLE dw.fact_measurement DROP CONSTRAINT FK_fact_date;
  ALTER TABLE dw.fact_measurement DROP CONSTRAINT FK_fact_cropcycle;
  ALTER TABLE dw.fact_measurement DROP CONSTRAINT FK_fact_sensor;
END
GO

IF OBJECT_ID('dw.dim_sensor','U') IS NOT NULL
BEGIN
  ALTER TABLE dw.dim_sensor DROP CONSTRAINT FK_dim_sensor_farm;
END
GO

IF OBJECT_ID('dw.dim_cropcycle','U') IS NOT NULL
BEGIN
  ALTER TABLE dw.dim_cropcycle DROP CONSTRAINT FK_dim_cropcycle_farm;
  ALTER TABLE dw.dim_cropcycle DROP CONSTRAINT FK_dim_cropcycle_croptype;
END
GO

DROP TABLE IF EXISTS dw.fact_measurement;
DROP TABLE IF EXISTS dw.dim_sensor;
DROP TABLE IF EXISTS dw.dim_cropcycle;
DROP TABLE IF EXISTS dw.dim_date;
DROP TABLE IF EXISTS dw.dim_croptype;
DROP TABLE IF EXISTS dw.dim_farm;
DROP TABLE IF EXISTS stg.staging_measurement;
DROP TABLE IF EXISTS stg.error_values;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dw')
    EXEC('CREATE SCHEMA dw;');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
    EXEC('CREATE SCHEMA stg;');
GO

IF OBJECT_ID('stg.staging_table', 'U') IS NOT NULL
    DROP TABLE stg.staging_table;
GO

CREATE TABLE stg.staging_table (
    farm_id VARCHAR(50) NOT NULL,
    region VARCHAR(100) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    sensor_id VARCHAR(50) NOT NULL,
    crop_type VARCHAR(50) NOT NULL,
    irrigation_type VARCHAR(50) NULL,
    fertilizer_type VARCHAR(50) NULL,
    pesticide_usage_ml FLOAT NULL,
    sowing_date DATE NULL,
    harvest_date DATE NULL,
    total_days INT NULL,
    yield_kg_per_hectare FLOAT NULL,
    crop_disease_status VARCHAR(50) NULL,
    full_date DATE NULL,
    soil_moisture_pct FLOAT NULL,
    soil_pH FLOAT NULL,
    temperature_C FLOAT NULL,
    rainfall_mm FLOAT NULL,
    humidity_pct FLOAT NULL,
    sunlight_hours FLOAT NULL,
    NDVI_index FLOAT NULL
);
GO

IF OBJECT_ID('stg.error_values', 'U') IS NOT NULL
    DROP TABLE stg.error_values;
GO

CREATE TABLE stg.error_values (
    farm_id VARCHAR(50) NULL,
    region VARCHAR(100) NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    sensor_id VARCHAR(50) NULL,
    crop_type VARCHAR(50) NULL,
    irrigation_type VARCHAR(50) NULL,
    fertilizer_type VARCHAR(50) NULL,
    pesticide_usage_ml FLOAT NULL,
    sowing_date DATE NULL,
    harvest_date DATE NULL,
    total_days INT NULL,
    yield_kg_per_hectare FLOAT NULL,
    crop_disease_status VARCHAR(50) NULL,
    full_date DATE NULL,
    soil_moisture_pct FLOAT NULL,
    soil_pH FLOAT NULL,
    temperature_C FLOAT NULL,
    rainfall_mm FLOAT NULL,
    humidity_pct FLOAT NULL,
    sunlight_hours FLOAT NULL,
    NDVI_index FLOAT NULL
);
GO

IF OBJECT_ID('dw.dim_farm', 'U') IS NOT NULL
    DROP TABLE dw.dim_farm;
GO

CREATE TABLE dw.dim_farm (
	farm_id VARCHAR(50) PRIMARY KEY,
    region VARCHAR(100) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL
);
GO

IF OBJECT_ID('dw.dim_croptype', 'U') IS NOT NULL
    DROP TABLE dw.dim_croptype;
GO

CREATE TABLE dw.dim_croptype (
    crop_type VARCHAR(50) PRIMARY KEY
);
GO

IF OBJECT_ID('dw.dim_sensor', 'U') IS NOT NULL
    DROP TABLE dw.dim_sensor;
GO

CREATE TABLE dw.dim_sensor (
    sensor_id VARCHAR(50) PRIMARY KEY,
    farm_id VARCHAR(50) NOT NULL,
    CONSTRAINT FK_dim_sensor_farm FOREIGN KEY (farm_id) REFERENCES dw.dim_farm(farm_id)
);
GO

IF OBJECT_ID('dw.dim_cropcycle', 'U') IS NOT NULL
    DROP TABLE dw.dim_cropcycle;
GO

CREATE TABLE dw.dim_cropcycle (
    cropcycle_id INT IDENTITY(1,1) PRIMARY KEY,
    crop_type VARCHAR(50) NOT NULL,
    farm_id VARCHAR(50) NOT NULL,
    irrigation_type VARCHAR(50) NULL,
    fertilizer_type VARCHAR(50) NULL,
    pesticide_usage_ml FLOAT NULL,
    sowing_date DATE NULL,
    harvest_date DATE NULL,
    total_days INT NULL,
    yield_kg_per_hectare FLOAT NULL,
    crop_disease_status VARCHAR(50) NULL,
    CONSTRAINT FK_dim_cropcycle_croptype FOREIGN KEY (crop_type) REFERENCES dw.dim_croptype(crop_type),
    CONSTRAINT FK_dim_cropcycle_farm FOREIGN KEY (farm_id) REFERENCES dw.dim_farm(farm_id)
);
GO

IF OBJECT_ID('dw.dim_date', 'U') IS NOT NULL
    DROP TABLE dw.dim_date;
GO

CREATE TABLE dw.dim_date (
    date_id INT IDENTITY(1,1) PRIMARY KEY,
    full_date DATE NOT NULL,
    year_no SMALLINT NOT NULL,
    month_no TINYINT NOT NULL,
    day_no TINYINT NOT NULL,
);
GO

IF OBJECT_ID('dw.fact_measurement', 'U') IS NOT NULL
    DROP TABLE dw.fact_measurement;
GO

CREATE TABLE dw.fact_measurement (
    measurement_id INT IDENTITY(1,1) PRIMARY KEY,
    sensor_id VARCHAR(50) NOT NULL,
    cropcycle_id INT NOT NULL,
    date_id INT NOT NULL,
    soil_moisture_pct FLOAT NULL,
    soil_pH FLOAT NULL,
    temperature_C FLOAT NULL,
    rainfall_mm FLOAT NULL,
    humidity_pct FLOAT NULL,
    sunlight_hours FLOAT NULL,
    NDVI_index FLOAT NULL,
    CONSTRAINT FK_fact_sensor FOREIGN KEY (sensor_id) REFERENCES dw.dim_sensor(sensor_id),
    CONSTRAINT FK_fact_cropcycle FOREIGN KEY (cropcycle_id) REFERENCES dw.dim_cropcycle(cropcycle_id),
    CONSTRAINT FK_fact_date FOREIGN KEY (date_id) REFERENCES dw.dim_date(date_id)
);
GO