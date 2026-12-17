create database hospital_operations_analytics;

use hospital_operations_analytics;

CREATE TABLE patients (
    patient_id VARCHAR(10) PRIMARY KEY,
    patient_name VARCHAR(100),
    age INT,
    gender VARCHAR(20),
    city VARCHAR(50),
    patient_type VARCHAR(30),
    preferred_time_slot VARCHAR(30),
    registration_date DATE
);

CREATE TABLE doctors (
    doctor_id VARCHAR(10) PRIMARY KEY,
    doctor_name VARCHAR(100),
    specialty VARCHAR(100),
    hire_date DATE,
    rating DECIMAL(3,2),
    employment_type VARCHAR(30),
    is_active VARCHAR(10)
);

CREATE TABLE rooms (
    room_id VARCHAR(10) PRIMARY KEY,
    room_type VARCHAR(50),
    floor INT,
    equipment_type VARCHAR(50),
    capacity INT,
    last_maintenance_date DATE,
    is_available VARCHAR(10)
);

CREATE TABLE appointments (
    appointment_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    appointment_date DATE,
    doctor_id VARCHAR(10),
    service_type VARCHAR(50),
    priority VARCHAR(30),
    estimated_cost DECIMAL(10,2),
    booking_channel VARCHAR(30),

    FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),

    FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
);


CREATE TABLE treatments (
    treatment_id VARCHAR(10) PRIMARY KEY,
    appointment_id VARCHAR(10),
    doctor_id VARCHAR(10),
    room_id VARCHAR(10),
    actual_treatment_date DATE,
    status VARCHAR(30),
    treatment_attempt INT,
    treatment_duration_min INT,
    waiting_time_min INT,
    treatment_cost DECIMAL(10,2),

    FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id),

    FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id),

    FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
);


show tables;

select count(*) as total_patients from patients;
select count(*) as total_patients from doctors;
select count(*) as total_patients from rooms;
select count(*) as total_patients from appointments;
select count(*) as total_patients from treatments;

select * from patients limit 5;
select * from doctors limit 5;
select * from rooms limit 5;
select * from appointments limit 5;
select * from treatments limit 5;

-- Sprint 3: Basic Analysis / Data Exploration
-- 1. What is the total number of patients
select count(*) as total_patients from patients;

-- 2. What is the total number of appointments?
select COUNT(*) AS total_appointments from appointments;

-- 3. What is the total number of treatment records?
select COUNT(*) AS total_treatments from treatments;

-- 4. What are the different medical service types?
select DISTINCT service_type from appointments;

-- 5. How many doctors are currently active?
select COUNT(*) AS active_doctors from doctors
WHERE is_active = 'Yes';

-- 6. What are the different room types?
select DISTINCT room_type from rooms;

-- 7. What is the total estimated appointment value?
select SUM(estimated_cost) AS total_estimated_value from appointments;

-- 8. What is the average treatment duration?
select AVG(treatment_duration_min) AS treatment_duration from treatments;

-- Sprint 4: Objective-Based Analysis
-- 4.1 Understand Patient and Appointment Demand
-- 1.Compare appointment volume across cities.
SELECT 
    p.city,
    COUNT(a.appointment_id) AS appointment_count
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
GROUP BY p.city
ORDER BY appointment_count DESC;

-- 2.Compare appointments across service types and priorities.
-- service_type
SELECT 
    service_type,
    COUNT(appointment_id) AS appointment_count
FROM appointments
GROUP BY service_type
ORDER BY appointment_count DESC;
-- priority
SELECT 
    priority,
    COUNT(appointment_id) AS appointment_count
FROM appointments
GROUP BY priority
ORDER BY appointment_count DESC;

-- 3.Examine appointment volume over time.
SELECT appointment_date,
COUNT(appointment_id) as appointment_count
FROM appointments
GROUP BY appointment_date
ORDER BY appointment_date;

-- 4.Compare estimated appointment value across patient types.
SELECT 
    p.patient_type,
    COUNT(a.appointment_id) AS appointment_count,
    SUM(a.estimated_cost) AS total_estimated_value,
    ROUND(AVG(a.estimated_cost), 2) AS average_appointment_value
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
GROUP BY p.patient_type
ORDER BY total_estimated_value DESC;

-- 5.Examine booking channels and their contribution to demand.
SELECT 
    booking_channel,
    COUNT(appointment_id) AS appointment_count
FROM appointments
GROUP BY booking_channel
ORDER BY appointment_count DESC;

-- INSIGHTS
-- Overall, the analysis highlights differences in patient demand across cities,medical services, priority levels, time periods, patient types, and booking channels.
-- These findings can help hospital management improve resource allocation, staffing, scheduling,and appointment capacity based on actual demand patterns.

-- 4.2 Understand Patient Appointment Behaviour
-- 1.Compare patients by number of appointments.
SELECT
    patient_id,
    COUNT(appointment_id) AS appointment_count
FROM appointments
GROUP BY patient_id
ORDER BY appointment_count DESC;

-- 2.Identify patients with higher cumulative estimated appointment value.
SELECT
    patient_id,
    SUM(estimated_cost) AS cumulative_estimated_value
FROM appointments
GROUP BY patient_id
ORDER BY cumulative_estimated_value DESC;

-- 3.Compare patient activity across cities.
SELECT
    p.city,
    COUNT(DISTINCT p.patient_id) AS active_patients
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
GROUP BY p.city
ORDER BY active_patients DESC;

-- 4.Compare General, Corporate, and Insurance patients.
SELECT
    p.patient_type,
    COUNT(a.appointment_id) AS appointment_count,
    SUM(a.estimated_cost) AS total_estimated_value,
    ROUND(AVG(a.estimated_cost), 2) AS average_appointment_value
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
WHERE p.patient_type IN ('General', 'Corporate', 'Insurance')
GROUP BY p.patient_type
ORDER BY total_estimated_value DESC;

-- 5.Examine patient booking patterns over time.
SELECT
    YEAR(appointment_date) AS year,
    MONTH(appointment_date) AS month,
    COUNT(appointment_id) AS appointment_count
FROM appointments
GROUP BY YEAR(appointment_date), MONTH(appointment_date)
ORDER BY year, month;

-- INSIGHTS
-- Patient appointment activity varies significantly, with P0216 having the highest cumulative estimated value of ₹81,348.37 and Kochi having the highest active patient count (57).
-- General patients have the highest appointment volume and total value, while Insurance patients have the highest average appointment value (₹4,826.18).
-- Appointment demand fluctuated in 2025, with July recording the highest appointments (276) and February the lowest (219).
-- Overall, these insights help identify active patients, high-value segments, geographic differences, and booking trends for better patient engagement, scheduling, and service planning.

-- 4.3 Evaluate Treatment Performance
-- 1.Compare treatment outcomes across cities.
SELECT
    p.city,
    t.status,
    COUNT(t.treatment_id) AS treatment_count
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
JOIN treatments t
    ON a.appointment_id = t.appointment_id
GROUP BY p.city,t.status
ORDER BY p.city,treatment_count DESC;

-- 2.Examine treatment duration and waiting time.
SELECT
    a.service_type,
    ROUND(AVG(t.treatment_duration_min), 2) AS avg_treatment_duration,
    ROUND(AVG(t.waiting_time_min), 2) AS avg_waiting_time
FROM appointments a
JOIN treatments t
    ON a.appointment_id = t.appointment_id
GROUP BY a.service_type
ORDER BY avg_waiting_time DESC;

-- 3.Compare Completed, Cancelled, No-Show, Rescheduled, and In Progress outcomes.
SELECT
    status,
    COUNT(treatment_id) AS treatment_count,
    ROUND(
        COUNT(treatment_id) * 100.0 /
        (SELECT COUNT(*) FROM treatments),2) AS percentage
FROM treatments
GROUP BY status
ORDER BY treatment_count DESC;

-- 4.Identify areas with higher treatment activity or poorer outcomes.
SELECT
    p.city,
    COUNT(t.treatment_id) AS total_treatments,
    SUM(CASE
        WHEN t.status IN ('Cancelled', 'No-Show', 'Rescheduled')
        THEN 1 ELSE 0
    END) AS poor_outcomes
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
JOIN treatments t
    ON a.appointment_id = t.appointment_id
GROUP BY p.city
ORDER BY poor_outcomes DESC;

-- 5.Compare treatment performance over time.
SELECT
    YEAR(actual_treatment_date) AS year,
    MONTH(actual_treatment_date) AS month,
    status,
    COUNT(treatment_id) AS treatment_count
FROM treatments
GROUP BY
    YEAR(actual_treatment_date),
    MONTH(actual_treatment_date),
    status
ORDER BY year,month,status;

-- INSIGHTS
-- Treatment performance analysis shows that 70.40% of treatments were completed, indicating generally strong treatment completion, while rescheduled, cancelled, and no-show cases remain areas for improvement.
-- Emergency Care had the longest average treatment duration, while Follow-up had the shortest. Kochi recorded the highest treatment activity but also relatively higher poor outcomes, requiring further attention.
-- Overall, these insights support better scheduling, staffing, appointment adherence, and treatment operations.

-- 4.4 Understand Doctor and Room Performance
-- 1.Compare the number of treatments handled by doctors.
SELECT
    d.doctor_id,
    d.doctor_name,
    COUNT(t.treatment_id) AS treatment_count
FROM doctors d
JOIN treatments t
    ON d.doctor_id = t.doctor_id
GROUP BY
    d.doctor_id,
    d.doctor_name
ORDER BY treatment_count DESC;

-- 2.Compare doctor performance across treatment outcomes.
SELECT
    d.doctor_id,
    d.doctor_name,
    t.status,
    COUNT(t.treatment_id) AS treatment_count
FROM doctors d
JOIN treatments t
    ON d.doctor_id = t.doctor_id
GROUP BY
    d.doctor_id,
    d.doctor_name,
    t.status
ORDER BY
    d.doctor_id,
    treatment_count DESC;
    
-- 3.Examine treatment duration across doctors.
SELECT
    d.doctor_name,
    COUNT(t.treatment_id) AS treatment_count,
    ROUND(AVG(t.treatment_duration_min), 2)
        AS avg_treatment_duration
FROM doctors d
JOIN treatments t
    ON d.doctor_id = t.doctor_id
GROUP BY
    d.doctor_id,
    d.doctor_name
ORDER BY avg_treatment_duration DESC;

-- 4.Compare room usage across room types and equipment types.
SELECT
    r.room_type,
    r.equipment_type,
    COUNT(t.treatment_id) AS treatment_count
FROM rooms r
JOIN treatments t
    ON r.room_id = t.room_id
GROUP BY
    r.room_type,
    r.equipment_type
ORDER BY treatment_count DESC;

-- 5.Evaluate treatment performance across rooms.
SELECT
    r.room_id,
    r.room_type,
    r.equipment_type,
    COUNT(t.treatment_id) AS treatment_count,
    ROUND(AVG(t.treatment_duration_min), 2) AS avg_duration,
    ROUND(AVG(t.waiting_time_min), 2) AS avg_waiting_time
FROM rooms r
JOIN treatments t
    ON r.room_id = t.room_id
GROUP BY
    r.room_id,
    r.room_type,
    r.equipment_type
ORDER BY treatment_count DESC;

-- INSIGHTS
-- Doctor and room performance showed significant differences in workload, treatment outcomes, duration, and waiting time.
-- Dr. Doctor_080 handled the highest number of treatments (66), while Dr. Doctor_039 handled the fewest (26). Room utilization also varied, with R006 handling the highest number of treatments (88) and some rooms showing higher waiting times.
-- These insights can help the hospital balance workloads, optimize room allocation, and improve resource utilization and patient flow.

-- 4.5 Identify Treatment and Appointment Problems
-- 1.Identify appointments requiring multiple treatment attempts.
SELECT
    appointment_id,
    COUNT(treatment_id) AS treatment_attempts
FROM treatments
GROUP BY appointment_id
HAVING COUNT(treatment_id) > 1
ORDER BY treatment_attempts DESC;

-- 2.Find common problem statuses and patterns.
SELECT
    status,
    COUNT(*) AS status_count
FROM treatments
WHERE status IN
    ('Cancelled', 'No-Show', 'Rescheduled')
GROUP BY status
ORDER BY status_count DESC;

-- 3.Compare waiting time for appointments with multiple attempts.
SELECT
    appointment_id,
    MAX(treatment_attempt) AS treatment_attempts,
    ROUND(AVG(waiting_time_min), 2) AS avg_waiting_time
FROM treatments
GROUP BY appointment_id
HAVING MAX(treatment_attempt) > 1
ORDER BY avg_waiting_time DESC;

-- 4.Identify cities or service types with more cancellations, no-shows, or rescheduling.
-- cities
SELECT
    p.city,
    t.status,
    COUNT(t.treatment_id) AS problem_count
FROM patients AS p
JOIN appointments AS a
    ON p.patient_id = a.patient_id
JOIN treatments AS t
    ON a.appointment_id = t.appointment_id
WHERE t.status IN ('Cancelled', 'No-Show', 'Rescheduled')
GROUP BY p.city, t.status
ORDER BY problem_count DESC;
-- service types
SELECT
    a.service_type,
    t.status,
    COUNT(t.treatment_id) AS problem_count
FROM appointments AS a
JOIN treatments AS t
    ON a.appointment_id = t.appointment_id
WHERE t.status IN ('Cancelled', 'No-Show', 'Rescheduled')
GROUP BY a.service_type, t.status
ORDER BY problem_count DESC;

-- 5.Investigate whether priority level is associated with waiting time or treatment outcomes.
-- Priority Level vs Waiting Time
SELECT
    a.priority,
    COUNT(t.treatment_id) AS treatment_count,
    ROUND(AVG(t.waiting_time_min), 2) AS avg_waiting_time
FROM appointments a
JOIN treatments t
    ON a.appointment_id = t.appointment_id
GROUP BY
    a.priority
ORDER BY
    avg_waiting_time DESC;
-- Priority Level vs Treatment Outcomes
SELECT
    a.priority,
    t.status,
    COUNT(t.treatment_id) AS treatment_count
FROM appointments a
JOIN treatments t
    ON a.appointment_id = t.appointment_id
GROUP BY
    a.priority,
    t.status
ORDER BY
    a.priority,
    treatment_count DESC;
    
-- INSIGHTS
-- The analysis identified rescheduling (366), cancellations (283), and no-shows (251) as key operational issues, with Consultation services showing the highest problem cases.
-- Kochi recorded the highest rescheduled and no-show cases, while Mumbai had the highest cancellations. 
-- Priority levels showed minimal difference in waiting times and treatment outcomes, helping management identify key areas for operational improvement.
    
