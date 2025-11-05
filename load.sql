 CREATE DATABASE IATI_Data;
USE IATI_Data;
GO
DROP TABLE IF EXISTS dim_activity;
CREATE TABLE dim_activity (
activity_id INT PRIMARY KEY,
activity_IATI_identifier VARCHAR(900),
activity_title VARCHAR(Max),
activity_description VARCHAR(Max),
activity_start_date DATE,
activity_end_date DATE
);
DROP TABLE IF EXISTS dim_reporting_org;
CREATE TABLE dim_reporting_org (
reporting_id INT PRIMARY KEY,
reporting_org VARCHAR(Max),
reporting_org_type VARCHAR(Max)
);
DROP TABLE IF EXISTS dim_providing_org;
CREATE TABLE dim_providing_org (
providing_id INT PRIMARY KEY,
providing_org VARCHAR(Max),
providing_org_type VARCHAR(Max)
);
DROP TABLE IF EXISTS dim_sector;
CREATE TABLE dim_sector (
sector_id INT PRIMARY KEY,
sector VARCHAR(Max),
sector_category VARCHAR(Max)
);
DROP TABLE IF EXISTS dim_receiving_org;
CREATE TABLE dim_receiving_org (
receiving_id INT PRIMARY KEY,
receiving_org NVARCHAR(Max),
receiving_org_type NVARCHAR(Max),
receiving_country_or_region NVARCHAR(Max)
);
DROP TABLE IF EXISTS dim_type;
CREATE TABLE dim_type (
type_id INT PRIMARY KEY,
aid_type VARCHAR(Max),
finance_type VARCHAR(Max),
flow_type VARCHAR(Max),
humanitarian_development VARCHAR(Max),
transaction_type VARCHAR(Max)
);
DROP TABLE IF EXISTS fct_financing;
CREATE TABLE fct_financing (
fact_id INT PRIMARY KEY,
activity_id INT,
reporting_id INT,
providing_id INT,
sector_id INT,
receiving_id INT,
type_id INT,
budget FLOAT,
disbursement_expenditure FLOAT,
FOREIGN KEY (activity_id) REFERENCES dim_activity(activity_id),
FOREIGN KEY (reporting_id) REFERENCES dim_reporting_org(reporting_id),
FOREIGN KEY (providing_id) REFERENCES dim_providing_org(providing_id),
FOREIGN KEY (sector_id) REFERENCES dim_sector(sector_id),
FOREIGN KEY (receiving_id) REFERENCES dim_receiving_org(receiving_id),
FOREIGN KEY (type_id) REFERENCES dim_type(type_id)
);
BULK INSERT dim_activity
FROM './dim_activity.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
BULK INSERT dim_reporting_org
FROM './dim_reporting_org.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
CODEPAGE = '65001'
);
BULK INSERT dim_providing_org
FROM './dim_providing_org.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
BULK INSERT dim_sector
FROM './dim_sector.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
BULK INSERT dim_receiving_org
FROM './dim_receiving_org.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
BULK INSERT dim_type
FROM './dim_type.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
BULK INSERT fct_financing
FROM './fct_financing.csv'
WITH (
FORMAT = 'CSV',
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
FIRSTROW = 2,
BATCHSIZE = 1000
);
SELECT TOP 100 * FROM dim_activity
SELECT TOP 100 * FROM dim_reporting_org
SELECT TOP 100 * FROM dim_providing_org
SELECT TOP 100 * FROM dim_sector
SELECT TOP 100 * FROM dim_receiving_org
SELECT TOP 100 * FROM dim_type
SELECT TOP 100 * FROM fct_financing