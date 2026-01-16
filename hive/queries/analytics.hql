-- Analytics Queries

-- Analytics Queries (High Memory Local Mode)
SET mapreduce.framework.name=local;
SET mapreduce.map.memory.mb=4096;
SET mapreduce.map.java.opts=-Xmx3072m;
SET mapreduce.reduce.memory.mb=4096;
SET mapreduce.reduce.java.opts=-Xmx3072m;
SET mapreduce.task.io.sort.mb=256;
SET hive.auto.convert.join=true;
SET hive.exec.mode.local.auto=true;

USE healthcare_db;

-- 1. Population Health Analytics: Average Vitals by Department
-- Identifies departments with higher acuity patients
SELECT 
    department,
    ROUND(AVG(heart_rate), 1) as avg_heart_rate,
    ROUND(AVG(temperature), 1) as avg_temperature,
    COUNT(*) as patient_count
FROM patients
GROUP BY department
ORDER BY avg_heart_rate DESC;

-- 2. Inventory Management: Top Revenue Generating Medications
-- detailed breakdown of medication sales
SELECT 
    m.medication_id,
    SUM(m.quantity) as total_units_sold,
    ROUND(SUM(m.cost), 2) as total_revenue
FROM medications m
GROUP BY m.medication_id
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Service Utilization: Patient Traffic by Hour
-- Helps in staffing optimization
SELECT 
    HOUR(checkin_time) as hour_of_day,
    COUNT(*) as total_patients
FROM patients
GROUP BY HOUR(checkin_time)
ORDER BY hour_of_day;
