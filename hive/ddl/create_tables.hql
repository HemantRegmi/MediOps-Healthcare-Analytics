-- Create Database
CREATE DATABASE IF NOT EXISTS healthcare_db;
USE healthcare_db;

-- 1. Landing Table (External) - Raw JSON data from HDFS
DROP TABLE IF EXISTS raw_healthcare_events;
CREATE EXTERNAL TABLE IF NOT EXISTS raw_healthcare_events (
    event_type STRING,
    event_id STRING,
    `timestamp` STRING,
    patient_id STRING,
    department STRING,
    vitals STRUCT<heart_rate:INT, temperature:FLOAT, blood_pressure:STRING>,
    medication_id STRING,
    quantity INT,
    cost FLOAT
)
ROW FORMAT SERDE 'org.apache.hive.hcatalog.data.JsonSerDe'
LOCATION '/user/healthcare/raw';

-- 2. Patients Table (Managed/Internal) - ORC format for performance
DROP TABLE IF EXISTS patients;
CREATE TABLE IF NOT EXISTS patients (
    patient_id STRING,
    event_id STRING,
    checkin_time TIMESTAMP,
    department STRING,
    heart_rate INT,
    temperature FLOAT,
    blood_pressure STRING
)
STORED AS ORC;

-- 3. Medications Table (Managed/Internal)
DROP TABLE IF EXISTS medications;
CREATE TABLE IF NOT EXISTS medications (
    medication_id STRING,
    patient_id STRING,
    dispense_time TIMESTAMP,
    quantity INT,
    cost FLOAT
)
STORED AS ORC;

-- 4. Inventory Table (Derived)
DROP TABLE IF EXISTS inventory_daily_summary;
CREATE TABLE IF NOT EXISTS inventory_daily_summary (
    medication_id STRING,
    report_date DATE,
    total_quantity_dispensed INT,
    total_revenue FLOAT
)
STORED AS ORC;
