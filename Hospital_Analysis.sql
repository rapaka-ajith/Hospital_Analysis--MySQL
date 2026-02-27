CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE patients (
    patient_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    date_of_birth DATE,
    contact_number BIGINT,
    address VARCHAR(255),
    registration_date DATE,
    insurance_provider VARCHAR(100),
    insurance_number VARCHAR(50),
    email VARCHAR(100)
);

CREATE TABLE doctors (
    doctor_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(100),
    phone_number BIGINT,
    years_experience INT,
    hospital_branch VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE appointments (
    appointment_id VARCHAR(20) PRIMARY KEY,
    patient_id VARCHAR(20),
    doctor_id VARCHAR(20),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(255),
    status VARCHAR(30),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE treatments (
    treatment_id VARCHAR(20) PRIMARY KEY,
    appointment_id VARCHAR(20),
    treatment_type VARCHAR(100),
    description VARCHAR(255),
    cost DECIMAL(10,2),
    treatment_date DATE,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE billing (
    bill_id VARCHAR(20) PRIMARY KEY,
    patient_id VARCHAR(20),
    treatment_id VARCHAR(20),
    bill_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    payment_status VARCHAR(30),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (treatment_id) REFERENCES treatments(treatment_id)
);


# 1. Which doctors have handled the highest number of appointments?

SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    COUNT(a.appointment_id) AS total_appointments
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
GROUP BY doctor_name
ORDER BY total_appointments DESC;

# 2 . What is the total revenue collected (only PAID bills)?
SELECT 
    SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid';

# 3. List all patients with unpaid bills?
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    b.amount,
    b.bill_date
FROM billing b
JOIN patients p ON b.patient_id = p.patient_id
WHERE b.payment_status = 'Unpaid';

#4 . What is the average treatment cost?
SELECT 
    ROUND(AVG(cost), 2) AS avg_treatment_cost
FROM treatments;

#5 . Which treatment type generates the highest revenue?
SELECT 
    treatment_type,
    SUM(cost) AS total_revenue
FROM treatments
GROUP BY treatment_type
ORDER BY total_revenue DESC
LIMIT 1;

#6. Find repeat patients (visited more than once)?
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    COUNT(a.appointment_id) AS visit_count
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
GROUP BY patient_name
HAVING COUNT(a.appointment_id) > 1;

# 7. Which doctors have more than 10 years of experience?
SELECT 
    CONCAT(first_name, ' ', last_name) AS doctor_name,
    specialization,
    years_experience
FROM doctors
WHERE years_experience > 10;

# 8. Which patients have insurance coverage?
SELECT 
    CONCAT(first_name, ' ', last_name) AS patient_name,
    insurance_provider,
    insurance_number
FROM patients
WHERE insurance_provider IS NOT NULL
  AND insurance_provider <> '';