USE healthcare_db;

-- Drop existing views/tables if they conflict (Views replace Tables here)
DROP VIEW IF EXISTS patients_view;
DROP VIEW IF EXISTS medications_view;
DROP VIEW IF EXISTS inventory_view;

-- Create Patients View (Schema-on-Read)
CREATE VIEW patients_view AS
SELECT
    patient_id,
    event_id,
    CAST(regexp_replace(`timestamp`, 'T', ' ') AS TIMESTAMP) AS event_time,
    department,
    vitals.heart_rate,
    vitals.temperature,
    vitals.blood_pressure
FROM raw_healthcare_events
WHERE event_type = 'patient_checkin';

-- Create Medications View
CREATE VIEW medications_view AS
SELECT
    medication_id,
    patient_id,
    CAST(regexp_replace(`timestamp`, 'T', ' ') AS TIMESTAMP) AS event_time,
    quantity,
    cost
FROM raw_healthcare_events
WHERE event_type = 'medication_dispense';

-- Inventory Summary View (Simple Aggregation - might fail on MR, but useful to have definition)
CREATE VIEW IF NOT EXISTS inventory_view AS
SELECT 
    medication_id, 
    COUNT(*) as dispense_count 
FROM raw_healthcare_events 
WHERE event_type = 'medication_dispense'
GROUP BY medication_id;
