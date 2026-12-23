-- =====================================================================
-- MAIN CODE  --  RUN THIS FIRST IN MySQL WORKBENCH
-- Database Fundamentals & Systems | Course Project
-- Hospital Information Management System (HIMS), schema: library_lab
-- Authors : NURO IVERSON CORACHI   | Student ID: 202453080124
--           NARTEH WILBERG MANTEY  | Student ID: 202453083005
-- =====================================================================
-- =====================================================================

-- =====================================================================
-- >>> BEGIN 01_schema.sql
-- =====================================================================

-- =====================================================================
-- Course Report Project | Database Fundamentals & Systems
-- Hospital Information Management System (HIMS)  --  schema: library_lab
-- Authors : NURO IVERSON CORACHI   | Student ID: 202453080124
--           NARTEH WILBERG MANTEY  | Student ID: 202453083005
-- File    : 01_schema.sql  (Conceptual -> Logical -> Physical design)
-- Target  : MySQL 8.0+ / MySQL Workbench only
-- 17 base tables, 25+ foreign keys, PK / UNIQUE / CHECK / DEFAULT / ENUM
-- =====================================================================

DROP DATABASE IF EXISTS library_lab;
CREATE DATABASE library_lab DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_lab;

SET NAMES utf8mb4;
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';

-- ---------------------------------------------------------------------
-- 1. DEPARTMENTS  (strong entity)
-- ---------------------------------------------------------------------
CREATE TABLE departments (
  department_id  INT AUTO_INCREMENT PRIMARY KEY,
  dept_code      VARCHAR(10)  NOT NULL UNIQUE,
  dept_name      VARCHAR(80)  NOT NULL UNIQUE,
  location       VARCHAR(60),
  phone          VARCHAR(20),
  annual_budget  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_dept_budget CHECK (annual_budget >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. STAFF  (all employees; supertype for DOCTORS)
-- ---------------------------------------------------------------------
CREATE TABLE staff (
  staff_id       INT AUTO_INCREMENT PRIMARY KEY,
  staff_no       VARCHAR(15) NOT NULL UNIQUE,
  first_name     VARCHAR(50) NOT NULL,
  last_name      VARCHAR(50) NOT NULL,
  gender         ENUM('M','F','O') NOT NULL DEFAULT 'O',
  date_of_birth  DATE NOT NULL,
  phone          VARCHAR(20) UNIQUE,
  email          VARCHAR(100) UNIQUE,
  department_id  INT NOT NULL,
  job_role       VARCHAR(40) NOT NULL,
  hire_date      DATE NOT NULL,
  salary         DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  status         ENUM('ACTIVE','ON_LEAVE','RESIGNED') NOT NULL DEFAULT 'ACTIVE',
  CONSTRAINT ck_staff_salary CHECK (salary >= 0),
  CONSTRAINT ck_staff_dates  CHECK (hire_date >= date_of_birth),
  CONSTRAINT fk_staff_dept FOREIGN KEY (department_id)
      REFERENCES departments (department_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_staff_dept (department_id),
  INDEX idx_staff_name (last_name, first_name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. DOCTORS  (subtype of STAFF, 1:1)
-- ---------------------------------------------------------------------
CREATE TABLE doctors (
  doctor_id        INT AUTO_INCREMENT PRIMARY KEY,
  staff_id         INT NOT NULL UNIQUE,
  license_no       VARCHAR(30) NOT NULL UNIQUE,
  specialization   VARCHAR(80) NOT NULL,
  qualification    VARCHAR(60),
  consultation_fee DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  years_experience TINYINT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT ck_doc_fee CHECK (consultation_fee >= 0),
  CONSTRAINT fk_doc_staff FOREIGN KEY (staff_id)
      REFERENCES staff (staff_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  INDEX idx_doc_spec (specialization),
  INDEX idx_doc_fee  (consultation_fee)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. PATIENTS
-- ---------------------------------------------------------------------
CREATE TABLE patients (
  patient_id        INT AUTO_INCREMENT PRIMARY KEY,
  patient_no        VARCHAR(15) NOT NULL UNIQUE,
  first_name        VARCHAR(50) NOT NULL,
  last_name         VARCHAR(50) NOT NULL,
  gender            ENUM('M','F','O') NOT NULL DEFAULT 'O',
  date_of_birth     DATE NOT NULL,
  blood_type        ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
  phone             VARCHAR(20) UNIQUE,
  email             VARCHAR(100),
  address           VARCHAR(150),
  emergency_contact VARCHAR(20),
  registered_at     DATE NOT NULL,
  status            ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  CONSTRAINT ck_patient_reg CHECK (registered_at >= date_of_birth),
  INDEX idx_patient_name (last_name, first_name),
  INDEX idx_patient_dob  (date_of_birth),
  INDEX idx_patient_blood (blood_type)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. WARDS
-- ---------------------------------------------------------------------
CREATE TABLE wards (
  ward_id       INT AUTO_INCREMENT PRIMARY KEY,
  ward_name     VARCHAR(60) NOT NULL UNIQUE,
  department_id INT NOT NULL,
  ward_type     ENUM('GENERAL','ICU','PEDIATRIC','MATERNITY','SURGICAL') NOT NULL DEFAULT 'GENERAL',
  bed_capacity  INT NOT NULL,
  CONSTRAINT ck_ward_capacity CHECK (bed_capacity > 0),
  CONSTRAINT fk_ward_dept FOREIGN KEY (department_id)
      REFERENCES departments (department_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_ward_dept (department_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. BEDS
-- ---------------------------------------------------------------------
CREATE TABLE beds (
  bed_id     INT AUTO_INCREMENT PRIMARY KEY,
  ward_id    INT NOT NULL,
  bed_number VARCHAR(10) NOT NULL,
  status     ENUM('AVAILABLE','OCCUPIED','MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
  daily_rate DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  CONSTRAINT uq_bed_ward UNIQUE (ward_id, bed_number),
  CONSTRAINT ck_bed_rate CHECK (daily_rate >= 0),
  CONSTRAINT fk_bed_ward FOREIGN KEY (ward_id)
      REFERENCES wards (ward_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  INDEX idx_bed_status (status)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. APPOINTMENTS
-- ---------------------------------------------------------------------
CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id     INT NOT NULL,
  doctor_id      INT NOT NULL,
  appointment_dt DATETIME NOT NULL,
  purpose        VARCHAR(150),
  status         ENUM('SCHEDULED','COMPLETED','CANCELLED','NO_SHOW') NOT NULL DEFAULT 'SCHEDULED',
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors (doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_appt_dt (appointment_dt),
  INDEX idx_appt_patient (patient_id),
  INDEX idx_appt_doctor_status (doctor_id, status)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. ADMISSIONS  (inpatient stays)
-- ---------------------------------------------------------------------
CREATE TABLE admissions (
  admission_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id   INT NOT NULL,
  bed_id       INT NOT NULL,
  doctor_id    INT NOT NULL,
  admit_dt     DATETIME NOT NULL,
  discharge_dt DATETIME NULL,
  diagnosis    VARCHAR(200),
  status       ENUM('ADMITTED','DISCHARGED','TRANSFERRED') NOT NULL DEFAULT 'ADMITTED',
  CONSTRAINT ck_adm_dates CHECK (discharge_dt IS NULL OR discharge_dt >= admit_dt),
  CONSTRAINT fk_adm_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_adm_bed FOREIGN KEY (bed_id)
      REFERENCES beds (bed_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_adm_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors (doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_adm_patient (patient_id),
  INDEX idx_adm_dates (admit_dt, discharge_dt)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. MEDICAL_RECORDS
-- ---------------------------------------------------------------------
CREATE TABLE medical_records (
  record_id    INT AUTO_INCREMENT PRIMARY KEY,
  patient_id   INT NOT NULL,
  doctor_id    INT NOT NULL,
  admission_id INT NULL,
  visit_dt     DATETIME NOT NULL,
  diagnosis    VARCHAR(200) NOT NULL,
  notes        TEXT,
  severity     ENUM('MILD','MODERATE','SEVERE') NOT NULL DEFAULT 'MILD',
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_rec_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_rec_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors (doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_rec_admission FOREIGN KEY (admission_id)
      REFERENCES admissions (admission_id)
      ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_rec_patient_dt (patient_id, visit_dt),
  INDEX idx_rec_diagnosis (diagnosis),
  INDEX idx_rec_admission (admission_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. MEDICINES
-- ---------------------------------------------------------------------
CREATE TABLE medicines (
  medicine_id  INT AUTO_INCREMENT PRIMARY KEY,
  med_code     VARCHAR(15) NOT NULL UNIQUE,
  med_name     VARCHAR(100) NOT NULL,
  category     VARCHAR(40),
  manufacturer VARCHAR(80),
  unit         VARCHAR(20) NOT NULL DEFAULT 'tablet',
  unit_price   DECIMAL(8,2) NOT NULL,
  stock_qty    INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 20,
  expiry_date  DATE,
  CONSTRAINT ck_med_price CHECK (unit_price >= 0),
  CONSTRAINT ck_med_stock CHECK (stock_qty >= 0),
  INDEX idx_med_category (category),
  INDEX idx_med_name (med_name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 11. PRESCRIPTIONS
-- ---------------------------------------------------------------------
CREATE TABLE prescriptions (
  prescription_id INT AUTO_INCREMENT PRIMARY KEY,
  record_id       INT NOT NULL,
  patient_id      INT NOT NULL,
  doctor_id       INT NOT NULL,
  issued_dt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status          ENUM('ACTIVE','DISPENSED','CANCELLED') NOT NULL DEFAULT 'ACTIVE',
  notes           VARCHAR(200),
  CONSTRAINT fk_pres_record FOREIGN KEY (record_id)
      REFERENCES medical_records (record_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pres_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pres_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors (doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_pres_patient (patient_id),
  INDEX idx_pres_dt (issued_dt)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 12. PRESCRIPTION_ITEMS  (associative entity, generated column)
-- ---------------------------------------------------------------------
CREATE TABLE prescription_items (
  item_id         INT AUTO_INCREMENT PRIMARY KEY,
  prescription_id INT NOT NULL,
  medicine_id     INT NOT NULL,
  dosage          VARCHAR(40),
  frequency       VARCHAR(40),
  duration_days   TINYINT UNSIGNED NOT NULL DEFAULT 1,
  quantity        INT NOT NULL,
  unit_price      DECIMAL(8,2) NOT NULL,
  line_total      DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
  CONSTRAINT uq_pres_med UNIQUE (prescription_id, medicine_id),
  CONSTRAINT ck_item_qty CHECK (quantity > 0),
  CONSTRAINT ck_item_price CHECK (unit_price >= 0),
  CONSTRAINT fk_item_pres FOREIGN KEY (prescription_id)
      REFERENCES prescriptions (prescription_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_item_med FOREIGN KEY (medicine_id)
      REFERENCES medicines (medicine_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_item_med (medicine_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 13. LAB_TESTS  (test catalogue)
-- ---------------------------------------------------------------------
CREATE TABLE lab_tests (
  test_id      INT AUTO_INCREMENT PRIMARY KEY,
  test_code    VARCHAR(15) NOT NULL UNIQUE,
  test_name    VARCHAR(100) NOT NULL,
  category     VARCHAR(40),
  normal_range VARCHAR(50),
  unit         VARCHAR(20),
  price        DECIMAL(8,2) NOT NULL,
  CONSTRAINT ck_test_price CHECK (price >= 0),
  INDEX idx_test_category (category)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 14. LAB_ORDERS
-- ---------------------------------------------------------------------
CREATE TABLE lab_orders (
  order_id     INT AUTO_INCREMENT PRIMARY KEY,
  record_id    INT NOT NULL,
  patient_id   INT NOT NULL,
  doctor_id    INT NOT NULL,
  test_id      INT NOT NULL,
  ordered_dt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  result_dt    DATETIME NULL,
  result_value VARCHAR(60),
  status       ENUM('ORDERED','IN_PROGRESS','COMPLETED','CANCELLED') NOT NULL DEFAULT 'ORDERED',
  CONSTRAINT fk_order_record FOREIGN KEY (record_id)
      REFERENCES medical_records (record_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_order_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_order_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors (doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_order_test FOREIGN KEY (test_id)
      REFERENCES lab_tests (test_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_order_status (status),
  INDEX idx_order_patient (patient_id),
  INDEX idx_order_test (test_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 15. BILLINGS  (generated total_amount column)
-- ---------------------------------------------------------------------
CREATE TABLE billings (
  bill_id        INT AUTO_INCREMENT PRIMARY KEY,
  bill_no        VARCHAR(20) NOT NULL UNIQUE,
  patient_id     INT NOT NULL,
  admission_id   INT NULL,
  bill_date      DATE NOT NULL,
  item_amount    DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  discount       DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  tax_amount     DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  total_amount   DECIMAL(10,2) GENERATED ALWAYS AS (item_amount - discount + tax_amount) STORED,
  payment_status ENUM('UNPAID','PARTIAL','PAID') NOT NULL DEFAULT 'UNPAID',
  CONSTRAINT ck_bill_amount CHECK (item_amount >= 0),
  CONSTRAINT ck_bill_discount CHECK (discount >= 0 AND discount <= item_amount),
  CONSTRAINT ck_bill_tax CHECK (tax_amount >= 0),
  CONSTRAINT fk_bill_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_bill_admission FOREIGN KEY (admission_id)
      REFERENCES admissions (admission_id)
      ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_bill_date (bill_date),
  INDEX idx_bill_status (payment_status),
  INDEX idx_bill_patient (patient_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 16. PAYMENTS
-- ---------------------------------------------------------------------
CREATE TABLE payments (
  payment_id   INT AUTO_INCREMENT PRIMARY KEY,
  bill_id      INT NOT NULL,
  payment_date DATE NOT NULL,
  amount       DECIMAL(10,2) NOT NULL,
  method       ENUM('CASH','CARD','INSURANCE','TRANSFER') NOT NULL DEFAULT 'CASH',
  reference_no VARCHAR(40),
  received_by  INT NULL,
  CONSTRAINT ck_pay_amount CHECK (amount > 0),
  CONSTRAINT fk_pay_bill FOREIGN KEY (bill_id)
      REFERENCES billings (bill_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pay_staff FOREIGN KEY (received_by)
      REFERENCES staff (staff_id)
      ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_pay_bill (bill_id),
  INDEX idx_pay_date (payment_date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 17. AUDIT_LOG  (robustness / traceability, filled by triggers)
-- ---------------------------------------------------------------------
CREATE TABLE audit_log (
  log_id     INT AUTO_INCREMENT PRIMARY KEY,
  table_name VARCHAR(50) NOT NULL,
  operation  VARCHAR(10) NOT NULL,
  record_id  INT,
  changed_by VARCHAR(100),
  changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  details    VARCHAR(255),
  INDEX idx_audit_time (changed_at),
  INDEX idx_audit_table (table_name, operation)
) ENGINE=InnoDB;

-- Physical-design verification (result sets visible in MySQL Workbench)
SELECT TABLE_NAME, ENGINE, TABLE_ROWS, DATA_LENGTH
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'library_lab'
ORDER BY TABLE_NAME;

SELECT CONSTRAINT_NAME, TABLE_NAME, CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'library_lab'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE, CONSTRAINT_NAME;

-- >>> END 01_schema.sql

-- =====================================================================
-- >>> BEGIN 02_programmability.sql
-- =====================================================================

-- =====================================================================
-- HIMS / library_lab -- 02_programmability.sql
-- Views, stored functions, stored procedures, triggers, scheduled event.
-- =====================================================================
USE library_lab;

-- ---------------------------------------------------------------------
-- VIEWS  (logical data independence + security layer)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_patient_directory AS
SELECT p.patient_id, p.patient_no,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
       p.gender, p.blood_type, p.phone, p.status
FROM patients p;

CREATE OR REPLACE VIEW v_doctor_profile AS
SELECT d.doctor_id, CONCAT(s.first_name, ' ', s.last_name) AS doctor_name,
       d.specialization, d.qualification, d.consultation_fee,
       d.years_experience, dep.dept_name, dep.location, s.email
FROM doctors d
JOIN staff s        ON s.staff_id = d.staff_id
JOIN departments dep ON dep.department_id = s.department_id;

CREATE OR REPLACE VIEW v_doctor_workload AS
SELECT d.doctor_id, CONCAT(s.first_name, ' ', s.last_name) AS doctor_name,
       d.specialization,
       COUNT(a.appointment_id) AS total_appointments,
       SUM(a.status = 'COMPLETED') AS completed,
       SUM(a.status = 'CANCELLED') AS cancelled,
       SUM(a.status = 'NO_SHOW')  AS no_shows
FROM doctors d
JOIN staff s ON s.staff_id = d.staff_id
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, s.first_name, s.last_name, d.specialization;

CREATE OR REPLACE VIEW v_bed_occupancy AS
SELECT w.ward_id, w.ward_name, w.ward_type, w.bed_capacity,
       COUNT(b.bed_id) AS installed_beds,
       SUM(b.status = 'AVAILABLE')   AS available_beds,
       SUM(b.status = 'OCCUPIED')    AS occupied_beds,
       SUM(b.status = 'MAINTENANCE') AS maintenance_beds
FROM wards w
LEFT JOIN beds b ON b.ward_id = w.ward_id
GROUP BY w.ward_id, w.ward_name, w.ward_type, w.bed_capacity;

CREATE OR REPLACE VIEW v_bill_balance AS
SELECT b.bill_id, b.bill_no, b.patient_id, b.bill_date,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       b.total_amount,
       COALESCE(SUM(pay.amount), 0) AS paid_amount,
       b.total_amount - COALESCE(SUM(pay.amount), 0) AS balance,
       b.payment_status
FROM billings b
JOIN patients p ON p.patient_id = b.patient_id
LEFT JOIN payments pay ON pay.bill_id = b.bill_id
GROUP BY b.bill_id, b.bill_no, b.patient_id, b.bill_date,
         p.first_name, p.last_name, b.total_amount, b.payment_status;

CREATE OR REPLACE VIEW v_prescription_detail AS
SELECT pr.prescription_id, pr.issued_dt, pr.status,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       m.med_name, m.category, pi.dosage, pi.frequency,
       pi.duration_days, pi.quantity, pi.unit_price, pi.line_total
FROM prescriptions pr
JOIN patients p  ON p.patient_id = pr.patient_id
JOIN prescription_items pi ON pi.prescription_id = pr.prescription_id
JOIN medicines m ON m.medicine_id = pi.medicine_id;

CREATE OR REPLACE VIEW v_lab_results AS
SELECT lo.order_id, lo.ordered_dt, lo.result_dt, lo.result_value, lo.status,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       lt.test_name, lt.category, lt.normal_range, lt.unit, lt.price,
       r.diagnosis
FROM lab_orders lo
JOIN patients p       ON p.patient_id = lo.patient_id
JOIN lab_tests lt     ON lt.test_id = lo.test_id
JOIN medical_records r ON r.record_id = lo.record_id;

-- ---------------------------------------------------------------------
-- STORED FUNCTIONS
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_patient_age;
CREATE FUNCTION fn_patient_age(p_dob DATE)
RETURNS INT DETERMINISTIC NO SQL
RETURN TIMESTAMPDIFF(YEAR, p_dob, CURDATE());

DROP FUNCTION IF EXISTS fn_bill_balance;
CREATE FUNCTION fn_bill_balance(p_bill_id INT)
RETURNS DECIMAL(10,2) DETERMINISTIC READS SQL DATA
RETURN (
  SELECT b.total_amount - COALESCE(SUM(pay.amount), 0)
  FROM billings b
  LEFT JOIN payments pay ON pay.bill_id = b.bill_id
  WHERE b.bill_id = p_bill_id
  GROUP BY b.total_amount
);

DROP FUNCTION IF EXISTS fn_stock_status;
CREATE FUNCTION fn_stock_status(p_medicine_id INT)
RETURNS VARCHAR(20) DETERMINISTIC READS SQL DATA
RETURN (
  SELECT CASE WHEN m.stock_qty = 0 THEN 'OUT_OF_STOCK'
              WHEN m.stock_qty < m.reorder_level THEN 'REORDER'
              ELSE 'OK' END
  FROM medicines m WHERE m.medicine_id = p_medicine_id
);

-- ---------------------------------------------------------------------
-- STORED PROCEDURES
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_patient_timeline;
CREATE PROCEDURE sp_patient_timeline(IN p_patient_id INT)
SELECT a.appointment_dt AS event_dt, 'APPOINTMENT' AS event_type,
       CONCAT('Doctor ', d.doctor_id, ' - ', a.status) AS event_detail
FROM appointments a
JOIN doctors d ON d.doctor_id = a.doctor_id
WHERE a.patient_id = p_patient_id
UNION ALL
SELECT r.visit_dt, 'CONSULTATION', CONCAT(r.severity, ' - ', r.diagnosis)
FROM medical_records r
WHERE r.patient_id = p_patient_id
ORDER BY event_dt;

DROP PROCEDURE IF EXISTS sp_available_beds;
CREATE PROCEDURE sp_available_beds()
SELECT w.ward_name, w.ward_type, b.bed_number, b.daily_rate
FROM beds b JOIN wards w ON w.ward_id = b.ward_id
WHERE b.status = 'AVAILABLE'
ORDER BY w.ward_name, b.bed_number;

DROP PROCEDURE IF EXISTS sp_medicine_reorder;
CREATE PROCEDURE sp_medicine_reorder()
SELECT m.medicine_id, m.med_code, m.med_name, m.stock_qty,
       m.reorder_level, fn_stock_status(m.medicine_id) AS stock_status
FROM medicines m
WHERE m.stock_qty < m.reorder_level
ORDER BY m.stock_qty;

DROP PROCEDURE IF EXISTS sp_department_summary;
CREATE PROCEDURE sp_department_summary(IN p_dept_name VARCHAR(80))
SELECT dep.dept_name, COUNT(DISTINCT s.staff_id) AS staff_count,
       COUNT(DISTINCT d.doctor_id) AS doctor_count,
       ROUND(AVG(s.salary), 2) AS average_salary,
       SUM(s.salary) AS payroll
FROM departments dep
LEFT JOIN staff s   ON s.department_id = dep.department_id
LEFT JOIN doctors d ON d.staff_id = s.staff_id
WHERE dep.dept_name = p_dept_name
GROUP BY dep.dept_name;

-- ---------------------------------------------------------------------
-- TRIGGERS  (robustness, audit trail, automatic status maintenance)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_patients_bi;
CREATE TRIGGER trg_patients_bi BEFORE INSERT ON patients
FOR EACH ROW SET NEW.patient_no = UPPER(NEW.patient_no);

DROP TRIGGER IF EXISTS trg_patients_ai;
CREATE TRIGGER trg_patients_ai AFTER INSERT ON patients
FOR EACH ROW
  INSERT INTO audit_log (table_name, operation, record_id, changed_by, details)
  VALUES ('patients', 'INSERT', NEW.patient_id, USER(),
          CONCAT('Registered patient ', NEW.patient_no));

DROP TRIGGER IF EXISTS trg_payments_ai;
CREATE TRIGGER trg_payments_ai AFTER INSERT ON payments
FOR EACH ROW
  INSERT INTO audit_log (table_name, operation, record_id, changed_by, details)
  VALUES ('payments', 'INSERT', NEW.payment_id, USER(),
          CONCAT('Payment ', NEW.amount, ' for bill ', NEW.bill_id));

DROP TRIGGER IF EXISTS trg_appointments_ad;
CREATE TRIGGER trg_appointments_ad AFTER DELETE ON appointments
FOR EACH ROW
  INSERT INTO audit_log (table_name, operation, record_id, changed_by, details)
  VALUES ('appointments', 'DELETE', OLD.appointment_id, USER(),
          CONCAT('Removed appointment of patient ', OLD.patient_id));

DROP TRIGGER IF EXISTS trg_lab_orders_bu;
CREATE TRIGGER trg_lab_orders_bu BEFORE UPDATE ON lab_orders
FOR EACH ROW
  SET NEW.status = IF(NEW.result_dt IS NOT NULL AND NEW.result_value IS NOT NULL,
                      'COMPLETED', NEW.status);

-- ---------------------------------------------------------------------
-- SCHEDULED EVENT (housekeeping; requires event_scheduler=ON to fire,
-- creating it never fails even when the scheduler is OFF)
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS ev_purge_old_audit;
CREATE EVENT ev_purge_old_audit
ON SCHEDULE EVERY 1 DAY
DO DELETE FROM audit_log WHERE changed_at < DATE_SUB(NOW(), INTERVAL 2 YEAR);

-- Programmability inventory
SELECT ROUTINE_NAME, ROUTINE_TYPE FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'library_lab' ORDER BY ROUTINE_TYPE, ROUTINE_NAME;
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'library_lab' ORDER BY TRIGGER_NAME;
SELECT TABLE_NAME, TABLE_TYPE FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'library_lab' AND TABLE_TYPE = 'VIEW' ORDER BY TABLE_NAME;

-- >>> END 02_programmability.sql

-- =====================================================================
-- >>> BEGIN 03_data.sql
-- =====================================================================

-- =====================================================================
-- HIMS / library_lab -- 03_data.sql
-- Deterministic demo data (explicit PKs -> stable foreign keys, repeatable
-- screenshots). Insert order follows the referential dependency graph.
-- =====================================================================
USE library_lab;

INSERT INTO departments (department_id, dept_code, dept_name, location, phone, annual_budget) VALUES
 (1,'D-CARD','Cardiology','Block A, 3F','025-58699101',4800000.00),
 (2,'D-NEUR','Neurology','Block A, 4F','025-58699102',3900000.00),
 (3,'D-ORTH','Orthopedics','Block B, 2F','025-58699103',4200000.00),
 (4,'D-PEDS','Pediatrics','Block C, 1F','025-58699104',3100000.00),
 (5,'D-LABR','Laboratory Medicine','Block D, 1F','025-58699105',2600000.00),
 (6,'D-EMER','Emergency Medicine','Block E, 1F','025-58699106',3500000.00);

INSERT INTO staff (staff_id, staff_no, first_name, last_name, gender, date_of_birth, phone, email, department_id, job_role, hire_date, salary, status) VALUES
 (1,'EMP-0001','Alan','Chen','M','1980-03-12','13800001001','alan.chen@hims.cn',1,'Cardiologist','2010-07-01',18500.00,'ACTIVE'),
 (2,'EMP-0002','Betty','Liu','F','1985-11-02','13800001002','betty.liu@hims.cn',2,'Neurologist','2012-09-01',16800.00,'ACTIVE'),
 (3,'EMP-0003','Charles','Wu','M','1978-06-23','13800001003','charles.wu@hims.cn',3,'Orthopedic Surgeon','2008-03-15',21000.00,'ACTIVE'),
 (4,'EMP-0004','Diana','Zhao','F','1988-09-14','13800001004','diana.zhao@hims.cn',4,'Pediatrician','2015-06-01',14200.00,'ACTIVE'),
 (5,'EMP-0005','Edward','Sun','M','1982-01-30','13800001005','edward.sun@hims.cn',6,'Emergency Physician','2013-02-01',15900.00,'ACTIVE'),
 (6,'EMP-0006','Fiona','He','F','1990-04-18','13800001006','fiona.he@hims.cn',5,'Lab Technician','2016-08-15',9200.00,'ACTIVE'),
 (7,'EMP-0007','George','Li','M','1991-12-05','13800001007','george.li@hims.cn',1,'Nurse','2017-01-10',8800.00,'ACTIVE'),
 (8,'EMP-0008','Helen','Xu','F','1993-02-17','13800001008','helen.xu@hims.cn',3,'Nurse','2018-04-01',8600.00,'ACTIVE'),
 (9,'EMP-0009','Ian','Zhou','M','1995-08-09','13800001009','ian.zhou@hims.cn',5,'Lab Technician','2020-07-01',8400.00,'ACTIVE'),
 (10,'EMP-0010','Julia','Wang','F','1992-05-21','13800001010','julia.wang@hims.cn',1,'Receptionist','2019-03-01',7200.00,'ACTIVE'),
 (11,'EMP-0011','Kevin','Guo','M','1987-10-11','13800001011','kevin.guo@hims.cn',2,'Neurologist','2014-11-01',15600.00,'ON_LEAVE'),
 (12,'EMP-0012','Linda','Cao','F','1994-03-03','13800001012','linda.cao@hims.cn',4,'Nurse','2021-05-01',8300.00,'ACTIVE');

INSERT INTO doctors (doctor_id, staff_id, license_no, specialization, qualification, consultation_fee, years_experience) VALUES
 (1,1,'MD-2010-0011','Cardiology','MD, PhD',120.00,16),
 (2,2,'MD-2012-0022','Neurology','MD',100.00,14),
 (3,3,'MD-2008-0033','Orthopedics','MD, MSc',150.00,18),
 (4,4,'MD-2015-0044','Pediatrics','MD',80.00,11),
 (5,5,'MD-2013-0055','Emergency Medicine','MD',90.00,13),
 (6,11,'MD-2014-0066','Neurology','MD, PhD',110.00,12);

INSERT INTO patients (patient_id, patient_no, first_name, last_name, gender, date_of_birth, blood_type, phone, email, address, emergency_contact, registered_at, status) VALUES
 (1,'PT-000001','John','Smith','M','1958-04-11','A+','13900001001','john.smith@example.cn','12 Zhongshan Rd, Nanjing','13911110001','2025-01-08','ACTIVE'),
 (2,'PT-000002','Mary','Johnson','F','1965-07-19','O+','13900001002','mary.j@example.cn','45 Beijing Rd, Nanjing','13911110002','2025-02-14','ACTIVE'),
 (3,'PT-000003','Robert','Brown','M','1972-02-28','B+','13900001003','rob.brown@example.cn','8 Xuefu Rd, Nanjing','13911110003','2025-03-22','ACTIVE'),
 (4,'PT-000004','Patricia','Davis','F','1980-12-05','AB+','13900001004','pat.davis@example.cn','77 Nanjing Rd, Nanjing','13911110004','2025-05-06','ACTIVE'),
 (5,'PT-000005','Michael','Wilson','M','1990-09-30','O-','13900001005','m.wilson@example.cn','3 Garden Lane, Nanjing','13911110005','2025-06-18','ACTIVE'),
 (6,'PT-000006','Jennifer','Moore','F','1976-06-14','A-','13900001006','jen.moore@example.cn','19 Lake Ave, Nanjing','13911110006','2025-08-02','ACTIVE'),
 (7,'PT-000007','David','Taylor','M','1955-01-22','B-','13900001007','d.taylor@example.cn','60 Hill St, Nanjing','13911110007','2025-09-11','ACTIVE'),
 (8,'PT-000008','Elizabeth','Anderson','F','1998-11-08','AB-','13900001008','liz.a@example.cn','22 River Rd, Nanjing','13911110008','2025-10-30','ACTIVE'),
 (9,'PT-000009','James','Thomas','M','1983-03-17','A+','13900001009','j.thomas@example.cn','91 East St, Nanjing','13911110009','2026-01-15','ACTIVE'),
 (10,'PT-000010','Linda','Jackson','F','1969-08-25','O+','13900001010','l.jackson@example.cn','5 South Rd, Nanjing','13911110010','2026-02-20','ACTIVE'),
 (11,'PT-000011','Daniel','White','M','2001-05-06','B+','13900001011','d.white@example.cn','33 West St, Nanjing','13911110011','2026-04-07','ACTIVE'),
 (12,'PT-000012','Sarah','Harris','F','1993-10-13','A+','13900001012','s.harris@example.cn','16 North Rd, Nanjing','13911110012','2026-05-19','ACTIVE'),
 (13,'PT-000013','Paul','Martin','M','1948-02-02','O-','13900001013','p.martin@example.cn','28 Old St, Nanjing','13911110013','2026-07-03','ACTIVE'),
 (14,'PT-000014','Emma','Clark','F','2015-04-19','A-','13900001014','emma.c@example.cn','7 School Lane, Nanjing','13911110014','2026-09-12','ACTIVE');

INSERT INTO wards (ward_id, ward_name, department_id, ward_type, bed_capacity) VALUES
 (1,'Ward A - Cardiac ICU',1,'ICU',8),
 (2,'Ward B - General Surgery',3,'GENERAL',12),
 (3,'Ward C - Pediatrics',4,'PEDIATRIC',10),
 (4,'Ward D - Neurology',2,'SURGICAL',6);

INSERT INTO beds (bed_id, ward_id, bed_number, status, daily_rate) VALUES
 (1,1,'A-01','OCCUPIED',320.00),
 (2,1,'A-02','AVAILABLE',320.00),
 (3,1,'A-03','MAINTENANCE',320.00),
 (4,2,'B-01','OCCUPIED',180.00),
 (5,2,'B-02','OCCUPIED',180.00),
 (6,2,'B-03','AVAILABLE',180.00),
 (7,2,'B-04','AVAILABLE',180.00),
 (8,3,'C-01','OCCUPIED',200.00),
 (9,3,'C-02','AVAILABLE',200.00),
 (10,3,'C-03','AVAILABLE',200.00),
 (11,4,'D-01','OCCUPIED',240.00),
 (12,4,'D-02','AVAILABLE',240.00);

INSERT INTO appointments (appointment_id, patient_id, doctor_id, appointment_dt, purpose, status) VALUES
 (1,1,1,'2026-01-20 09:00:00','Chest pain follow-up','COMPLETED'),
 (2,2,2,'2026-02-11 10:30:00','Recurrent headache','COMPLETED'),
 (3,3,3,'2026-03-05 14:00:00','Knee pain assessment','COMPLETED'),
 (4,14,4,'2026-04-02 09:30:00','Childhood vaccination','COMPLETED'),
 (5,5,5,'2026-05-17 11:00:00','Acute abdominal pain','COMPLETED'),
 (6,1,1,'2026-06-21 09:00:00','Hypertension review','COMPLETED'),
 (7,7,1,'2026-07-08 15:30:00','Arrhythmia screening','COMPLETED'),
 (8,9,3,'2026-08-14 10:00:00','Fracture follow-up','COMPLETED'),
 (9,10,6,'2026-09-02 13:30:00','Migraine consultation','CANCELLED'),
 (10,13,2,'2026-09-25 09:00:00','Dizziness evaluation','NO_SHOW'),
 (11,4,4,'2026-10-06 10:00:00','General check-up','COMPLETED'),
 (12,6,1,'2026-10-19 08:30:00','ECG review','COMPLETED'),
 (13,11,5,'2026-11-04 16:00:00','Sports injury','COMPLETED'),
 (14,12,6,'2026-11-23 11:30:00','Sleep disorder','COMPLETED'),
 (15,8,4,'2026-12-08 09:30:00','Annual physical','COMPLETED'),
 (16,3,3,'2026-12-28 14:30:00','Post-operative review','SCHEDULED');

INSERT INTO admissions (admission_id, patient_id, bed_id, doctor_id, admit_dt, discharge_dt, diagnosis, status) VALUES
 (1,1,1,1,'2026-01-22 08:15:00','2026-01-28 10:00:00','Acute myocardial infarction','DISCHARGED'),
 (2,3,4,3,'2026-03-08 09:40:00','2026-03-15 11:20:00','Tibial fracture','DISCHARGED'),
 (3,7,11,2,'2026-07-10 21:05:00','2026-07-16 09:30:00','Transient ischaemic attack','DISCHARGED'),
 (4,14,8,4,'2026-08-01 13:00:00','2026-08-04 10:00:00','Acute bronchiolitis','DISCHARGED'),
 (5,9,5,3,'2026-08-18 07:50:00','2026-08-24 14:00:00','Lumbar disc herniation','DISCHARGED'),
 (6,13,1,1,'2026-12-15 18:20:00',NULL,'Congestive heart failure','ADMITTED');

INSERT INTO medical_records (record_id, patient_id, doctor_id, admission_id, visit_dt, diagnosis, notes, severity) VALUES
 (1,1,1,NULL,'2026-01-20 09:20:00','Essential hypertension','BP 150/95, started ACE inhibitor','MODERATE'),
 (2,1,1,1,'2026-01-22 08:40:00','Acute myocardial infarction','Admitted to cardiac ICU, PCI performed','SEVERE'),
 (3,2,2,NULL,'2026-02-11 10:45:00','Migraine without aura','Advised regular sleep, prescribed analgesics','MILD'),
 (4,3,3,NULL,'2026-03-05 14:20:00','Knee osteoarthritis','X-ray ordered','MODERATE'),
 (5,3,3,2,'2026-03-08 10:00:00','Tibial fracture','Open reduction and internal fixation','SEVERE'),
 (6,14,4,4,'2026-08-01 13:30:00','Acute bronchiolitis','Nebulisation and observation','MODERATE'),
 (7,7,2,3,'2026-07-10 21:30:00','Transient ischaemic attack','Carotid Doppler requested','SEVERE'),
 (8,9,3,5,'2026-08-18 08:10:00','Lumbar disc herniation','MRI confirmed L4-L5 protrusion','MODERATE'),
 (9,6,1,NULL,'2026-10-19 08:50:00','Sinus tachycardia','ECG within normal limits','MILD'),
 (10,12,6,NULL,'2026-11-23 11:45:00','Chronic insomnia','Sleep hygiene counselling','MILD'),
 (11,13,1,6,'2026-12-15 18:40:00','Congestive heart failure','Diuretic therapy, monitor fluid balance','SEVERE'),
 (12,11,5,NULL,'2026-11-04 16:20:00','Ankle sprain','RICE protocol advised','MILD');

INSERT INTO medicines (medicine_id, med_code, med_name, category, manufacturer, unit, unit_price, stock_qty, reorder_level, expiry_date) VALUES
 (1,'MED-001','Amlodipine 5mg','Antihypertensive','Nanjing Pharma','tablet',1.20,500,100,'2028-06-30'),
 (2,'MED-002','Atorvastatin 20mg','Lipid-lowering','Jiangsu Bio','tablet',3.50,80,100,'2027-12-31'),
 (3,'MED-003','Aspirin 100mg','Antiplatelet','Nanjing Pharma','tablet',0.60,1200,200,'2029-01-31'),
 (4,'MED-004','Metoprolol 25mg','Beta blocker','HuaBei Pharma','tablet',1.80,15,50,'2027-09-30'),
 (5,'MED-005','Ibuprofen 200mg','Analgesic','Jiangsu Bio','tablet',0.90,600,150,'2028-03-31'),
 (6,'MED-006','Amoxicillin 500mg','Antibiotic','HuaBei Pharma','capsule',2.40,40,80,'2027-08-31'),
 (7,'MED-007','Furosemide 20mg','Diuretic','Nanjing Pharma','tablet',0.80,8,50,'2027-05-31'),
 (8,'MED-008','Metformin 500mg','Antidiabetic','Jiangsu Bio','tablet',1.10,300,100,'2028-11-30'),
 (9,'MED-009','Salbutamol inhaler','Bronchodilator','HuaBei Pharma','inhaler',28.00,0,20,'2027-10-31'),
 (10,'MED-010','Paracetamol 500mg','Antipyretic','Nanjing Pharma','tablet',0.50,900,200,'2029-04-30');

INSERT INTO prescriptions (prescription_id, record_id, patient_id, doctor_id, issued_dt, status, notes) VALUES
 (1,1,1,1,'2026-01-20 09:40:00','DISPENSED','Take once daily in the morning'),
 (2,2,1,1,'2026-01-23 09:00:00','DISPENSED','Post-PCI dual antiplatelet therapy'),
 (3,3,2,2,'2026-02-11 11:00:00','DISPENSED','As needed, max 2 tablets daily'),
 (4,4,3,3,'2026-03-05 14:40:00','DISPENSED','Short course with food'),
 (5,6,14,4,'2026-08-01 14:00:00','DISPENSED','Paediatric dose'),
 (6,7,7,2,'2026-07-11 08:00:00','DISPENSED','Secondary prevention'),
 (7,8,9,3,'2026-08-19 09:00:00','ACTIVE','Review after 7 days'),
 (8,11,13,1,'2026-12-16 09:00:00','ACTIVE','Monitor electrolytes');

INSERT INTO prescription_items (item_id, prescription_id, medicine_id, dosage, frequency, duration_days, quantity, unit_price) VALUES
 (1,1,1,'5 mg','Once daily',30,30,1.20),
 (2,2,3,'100 mg','Once daily',30,30,0.60),
 (3,2,2,'20 mg','At bedtime',30,30,3.50),
 (4,3,5,'200 mg','As needed',10,20,0.90),
 (5,4,5,'200 mg','Twice daily',14,28,0.90),
 (6,5,6,'250 mg','Three times daily',7,21,2.40),
 (7,6,3,'100 mg','Once daily',30,30,0.60),
 (8,6,4,'25 mg','Twice daily',30,60,1.80),
 (9,7,5,'200 mg','Three times daily',10,30,0.90),
 (10,8,7,'20 mg','Once daily',14,14,0.80),
 (11,8,1,'5 mg','Once daily',30,30,1.20),
 (12,1,8,'500 mg','Twice daily',30,60,1.10),
 (13,3,10,'500 mg','As needed',10,20,0.50),
 (14,4,3,'100 mg','Once daily',14,14,0.60);

INSERT INTO lab_tests (test_id, test_code, test_name, category, normal_range, unit, price) VALUES
 (1,'LT-CBC','Complete Blood Count','Haematology','4.0-10.0','10^9/L',35.00),
 (2,'LT-ECG','Electrocardiogram','Cardiology','60-100','bpm',80.00),
 (3,'LT-LIP','Lipid Profile','Biochemistry','<5.2','mmol/L',65.00),
 (4,'LT-GLU','Fasting Glucose','Biochemistry','3.9-6.1','mmol/L',25.00),
 (5,'LT-MRI','MRI L-spine','Radiology','NA','scan',680.00),
 (6,'LT-XRAY','X-ray Knee','Radiology','NA','scan',120.00),
 (7,'LT-CRP','C-Reactive Protein','Immunology','<10','mg/L',55.00),
 (8,'LT-ELE','Serum Electrolytes','Biochemistry','135-145','mmol/L',45.00);

INSERT INTO lab_orders (order_id, record_id, patient_id, doctor_id, test_id, ordered_dt, result_dt, result_value, status) VALUES
 (1,1,1,1,3,'2026-01-20 09:30:00','2026-01-20 14:00:00','6.1','COMPLETED'),
 (2,2,1,1,2,'2026-01-22 09:00:00','2026-01-22 10:00:00','78','COMPLETED'),
 (3,2,1,1,1,'2026-01-22 09:05:00','2026-01-22 12:00:00','8.4','COMPLETED'),
 (4,4,3,3,6,'2026-03-05 14:30:00','2026-03-05 16:00:00','Normal','COMPLETED'),
 (5,5,3,3,1,'2026-03-08 10:10:00','2026-03-08 13:00:00','9.2','COMPLETED'),
 (6,6,14,4,7,'2026-08-01 13:40:00','2026-08-01 17:00:00','18','COMPLETED'),
 (7,7,7,2,5,'2026-07-11 08:10:00','2026-07-11 15:00:00','Mild stenosis','COMPLETED'),
 (8,8,9,3,5,'2026-08-18 08:20:00','2026-08-18 16:00:00','L4-L5 protrusion','COMPLETED'),
 (9,9,6,1,2,'2026-10-19 09:00:00','2026-10-19 10:00:00','92','COMPLETED'),
 (10,10,12,6,4,'2026-11-23 12:00:00','2026-11-24 08:00:00','5.4','COMPLETED'),
 (11,11,13,1,8,'2026-12-16 07:00:00','2026-12-16 11:00:00','138','COMPLETED'),
 (12,11,13,1,1,'2026-12-18 07:00:00',NULL,NULL,'IN_PROGRESS');

INSERT INTO billings (bill_id, bill_no, patient_id, admission_id, bill_date, item_amount, discount, tax_amount, payment_status) VALUES
 (1,'BILL-2026-0001',1,1,'2026-01-28',2860.00,100.00,82.80,'PAID'),
 (2,'BILL-2026-0002',1,NULL,'2026-01-20',155.00,0.00,4.65,'PAID'),
 (3,'BILL-2026-0003',3,2,'2026-03-15',5420.00,200.00,156.60,'PAID'),
 (4,'BILL-2026-0004',7,3,'2026-07-16',3180.00,0.00,95.40,'PARTIAL'),
 (5,'BILL-2026-0005',14,4,'2026-08-04',960.00,60.00,27.00,'PAID'),
 (6,'BILL-2026-0006',9,5,'2026-08-24',4760.00,0.00,142.80,'PARTIAL'),
 (7,'BILL-2026-0007',2,NULL,'2026-02-11',135.00,0.00,4.05,'PAID'),
 (8,'BILL-2026-0008',13,6,'2026-12-18',2240.00,0.00,67.20,'UNPAID'),
 (9,'BILL-2026-0009',12,NULL,'2026-11-23',155.00,0.00,4.65,'UNPAID'),
 (10,'BILL-2026-0010',11,NULL,'2026-11-04',210.00,10.00,6.00,'PAID');

INSERT INTO payments (payment_id, bill_id, payment_date, amount, method, reference_no, received_by) VALUES
 (1,1,'2026-01-28',2842.80,'CARD','TX-000001',10),
 (2,2,'2026-01-20',159.65,'CASH','TX-000002',10),
 (3,3,'2026-03-15',5376.60,'TRANSFER','TX-000003',10),
 (4,4,'2026-07-16',1500.00,'INSURANCE','TX-000004',10),
 (5,4,'2026-08-02',1000.00,'CARD','TX-000005',10),
 (6,5,'2026-08-04',927.00,'CASH','TX-000006',12),
 (7,6,'2026-08-25',2000.00,'INSURANCE','TX-000007',8),
 (8,7,'2026-02-11',139.05,'CASH','TX-000008',10),
 (9,10,'2026-11-04',206.00,'CARD','TX-000009',10),
 (10,6,'2026-09-01',900.00,'CASH','TX-000010',8);

-- Constraint enforcement (ck_pay_amount, foreign keys, CHECK, UNIQUE) is
-- demonstrated safely inside a rolled-back transaction in 04_optimization.sql.

-- Row-count verification (all 17 tables)
SELECT 'departments' AS tbl, COUNT(*) AS rows_loaded FROM departments
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'patients', COUNT(*) FROM patients
UNION ALL SELECT 'wards', COUNT(*) FROM wards
UNION ALL SELECT 'beds', COUNT(*) FROM beds
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'admissions', COUNT(*) FROM admissions
UNION ALL SELECT 'medical_records', COUNT(*) FROM medical_records
UNION ALL SELECT 'medicines', COUNT(*) FROM medicines
UNION ALL SELECT 'prescriptions', COUNT(*) FROM prescriptions
UNION ALL SELECT 'prescription_items', COUNT(*) FROM prescription_items
UNION ALL SELECT 'lab_tests', COUNT(*) FROM lab_tests
UNION ALL SELECT 'lab_orders', COUNT(*) FROM lab_orders
UNION ALL SELECT 'billings', COUNT(*) FROM billings
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'audit_log', COUNT(*) FROM audit_log;

-- >>> END 03_data.sql

-- =====================================================================
-- >>> BEGIN 04_optimization.sql
-- =====================================================================

-- =====================================================================
-- HIMS / library_lab -- 04_optimization.sql
-- (A) PERFORMANCE: composite / covering indexes, optimiser statistics,
--     EXPLAIN plans, index inventory.
-- (B) ROBUSTNESS : transactional integrity, savepoints, safe constraint
--     violation demonstration, generated columns, audit trail.
-- =====================================================================
USE library_lab;

-- ---------------------------------------------------------------------
-- A1. COMPOSITE INDEXES for the actual workload (selective prefix first)
-- ---------------------------------------------------------------------
CREATE INDEX idx_appt_status_dt   ON appointments (status, appointment_dt);
CREATE INDEX idx_rec_visit_sev    ON medical_records (visit_dt, severity);
CREATE INDEX idx_pay_method_date  ON payments (method, payment_date);
CREATE INDEX idx_bill_patient_date ON billings (patient_id, bill_date);
CREATE INDEX idx_adm_status_dates ON admissions (status, admit_dt, discharge_dt);
CREATE INDEX idx_staff_status_role ON staff (status, job_role);
CREATE INDEX idx_med_stock        ON medicines (stock_qty, reorder_level);
CREATE INDEX idx_lab_order_date   ON lab_orders (ordered_dt, status);

-- Refresh optimiser statistics so EXPLAIN reflects real cardinalities
ANALYZE TABLE patients, appointments, medical_records, billings, payments,
              admissions, prescriptions, prescription_items;

-- ---------------------------------------------------------------------
-- A2. EXECUTION PLANS  (screenshots: copy the EXPLAIN output grid)
-- ---------------------------------------------------------------------

EXPLAIN
SELECT d.specialization, COUNT(*) AS visits,
       ROUND(AVG(d.consultation_fee), 2) AS avg_fee
FROM doctors d
JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.specialization;




-- ---------------------------------------------------------------------
-- A3. INDEX / STORAGE INVENTORY
-- ---------------------------------------------------------------------
SELECT TABLE_NAME, INDEX_NAME, COLUMN_NAME, SEQ_IN_INDEX, NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'library_lab'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

SELECT TABLE_NAME, TABLE_ROWS,
       ROUND(DATA_LENGTH/1024, 2)    AS data_kb,
       ROUND(INDEX_LENGTH/1024, 2)  AS index_kb,
       ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'library_lab'
ORDER BY (DATA_LENGTH + INDEX_LENGTH) DESC;

-- ---------------------------------------------------------------------
-- A4. OPTIMISED REPORTING QUERIES (used in the performance analysis)
-- ---------------------------------------------------------------------
SELECT YEAR(b.bill_date) AS yr, MONTH(b.bill_date) AS mon,
       COUNT(*) AS bills, SUM(b.total_amount) AS billed,
       SUM(vb.paid_amount) AS collected,
       ROUND(100 * SUM(vb.paid_amount) / NULLIF(SUM(b.total_amount), 0), 2) AS collection_rate_pct
FROM billings b
JOIN v_bill_balance vb ON vb.bill_id = b.bill_id
GROUP BY YEAR(b.bill_date), MONTH(b.bill_date) WITH ROLLUP;

SELECT * FROM v_doctor_workload ORDER BY total_appointments DESC;
SELECT * FROM v_bed_occupancy;
SELECT * FROM v_bill_balance WHERE balance > 0 ORDER BY balance DESC;

-- ---------------------------------------------------------------------
-- B1. ROBUSTNESS: transaction + savepoint + rollback (zero data damage)
-- ---------------------------------------------------------------------
START TRANSACTION;
  INSERT INTO audit_log (table_name, operation, record_id, changed_by, details)
  VALUES ('payments', 'TEST', 0, USER(), 'Temporary row for rollback test');
  SAVEPOINT sv_before_bad_payment;
  -- INTENTIONALLY COMMENTED: this INSERT would be rejected by ck_pay_amount
  -- (amount > 0), by fk_pay_bill for an unknown bill, or by a CHECK/UNIQUE rule.
  -- INSERT INTO payments (bill_id, payment_date, amount) VALUES (1, '2026-12-22', 0.00);
  -- INSERT INTO payments (bill_id, payment_date, amount) VALUES (999, '2026-12-22', 10.00);
  -- INSERT INTO patients (patient_no, first_name, last_name, date_of_birth, registered_at)
  --   VALUES ('PT-000001', 'Duplicate', 'Patient', '1990-01-01', '2026-01-01');
  ROLLBACK TO SAVEPOINT sv_before_bad_payment;
ROLLBACK;

SELECT COUNT(*) AS temporary_audit_rows_left
FROM audit_log WHERE operation = 'TEST';

-- ---------------------------------------------------------------------
-- B2. ROBUSTNESS INVENTORY (constraints, triggers, generated columns)
-- ---------------------------------------------------------------------
SELECT tc.TABLE_NAME, tc.CONSTRAINT_NAME, tc.CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS tc
WHERE tc.CONSTRAINT_SCHEMA = 'library_lab'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_TYPE;

SELECT tc.TABLE_NAME, cc.CONSTRAINT_NAME, cc.CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS cc
JOIN information_schema.TABLE_CONSTRAINTS tc
  ON tc.CONSTRAINT_SCHEMA = cc.CONSTRAINT_SCHEMA
 AND tc.CONSTRAINT_NAME   = cc.CONSTRAINT_NAME
WHERE cc.CONSTRAINT_SCHEMA = 'library_lab' AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, cc.CONSTRAINT_NAME;

SELECT TABLE_NAME, COLUMN_NAME, GENERATION_EXPRESSION
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'library_lab' AND GENERATION_EXPRESSION <> ''
ORDER BY TABLE_NAME, COLUMN_NAME;

SELECT COUNT(*) AS audited_events,
       MIN(changed_at) AS first_event, MAX(changed_at) AS last_event
FROM audit_log;

-- ---------------------------------------------------------------------
-- B3. SECURE DATA REPAIR EXAMPLE (trigger keeps lab status consistent)
-- ---------------------------------------------------------------------
UPDATE lab_orders
SET result_value = '9.1', result_dt = '2026-12-18 12:00:00'
WHERE order_id = 12;

SELECT order_id, result_value, result_dt, status
FROM lab_orders WHERE order_id = 12;

-- >>> END 04_optimization.sql

-- =====================================================================
-- >>> BEGIN 05_security.sql
-- =====================================================================

-- =====================================================================
-- HIMS / library_lab -- 05_security.sql
-- Role-based access control, least privilege, column-level privileges,
-- view-level privileges, routine EXECUTE privilege and REVOKE verification.
-- Run as root (or any account with CREATE ROLE / CREATE USER / GRANT OPTION).
-- =====================================================================
USE library_lab;

-- Idempotent re-run support
DROP USER IF EXISTS 'hms_report'@'localhost';
DROP USER IF EXISTS 'hms_app'@'localhost';
DROP ROLE IF EXISTS 'hms_readonly';
DROP ROLE IF EXISTS 'hms_clinician';
DROP ROLE IF EXISTS 'hms_admin';

-- ---------------------------------------------------------------------
-- 1. ROLES
-- ---------------------------------------------------------------------
CREATE ROLE 'hms_readonly';
CREATE ROLE 'hms_clinician';
CREATE ROLE 'hms_admin';

GRANT SELECT ON library_lab.* TO 'hms_readonly';
GRANT SELECT, INSERT, UPDATE ON library_lab.* TO 'hms_clinician';
GRANT ALL PRIVILEGES ON library_lab.* TO 'hms_admin';

-- ---------------------------------------------------------------------
-- 2. USERS  (strong passwords, localhost only -> no remote exposure)
-- ---------------------------------------------------------------------
CREATE USER 'hms_report'@'localhost' IDENTIFIED BY 'Hms@2026#Report';
CREATE USER 'hms_app'@'localhost'    IDENTIFIED BY 'Hms@2026#App';

GRANT 'hms_readonly'  TO 'hms_report'@'localhost';
GRANT 'hms_clinician' TO 'hms_app'@'localhost';
SET DEFAULT ROLE ALL TO 'hms_report'@'localhost';
SET DEFAULT ROLE ALL TO 'hms_app'@'localhost';

-- ---------------------------------------------------------------------
-- 3. LEAST PRIVILEGE / COLUMN-LEVEL & VIEW-LEVEL GRANTS
-- ---------------------------------------------------------------------
-- Read-only analyst sees only non-sensitive columns of the base table and
-- the curated views; salary, licence numbers and notes stay hidden.
GRANT SELECT (patient_id, patient_no, first_name, last_name, gender)
  ON library_lab.patients TO 'hms_report'@'localhost';
GRANT SELECT ON library_lab.v_doctor_workload   TO 'hms_report'@'localhost';
GRANT SELECT ON library_lab.v_bed_occupancy     TO 'hms_report'@'localhost';
GRANT SELECT ON library_lab.v_bill_balance      TO 'hms_report'@'localhost';
GRANT EXECUTE ON PROCEDURE library_lab.sp_medicine_reorder TO 'hms_report'@'localhost';

-- Application account may call clinical routines but cannot DROP/ALTER.
GRANT EXECUTE ON PROCEDURE library_lab.sp_patient_timeline   TO 'hms_app'@'localhost';
GRANT EXECUTE ON PROCEDURE library_lab.sp_available_beds     TO 'hms_app'@'localhost';
GRANT EXECUTE ON PROCEDURE library_lab.sp_department_summary TO 'hms_app'@'localhost';
GRANT EXECUTE ON FUNCTION  library_lab.fn_patient_age        TO 'hms_app'@'localhost';
GRANT EXECUTE ON FUNCTION  library_lab.fn_bill_balance       TO 'hms_app'@'localhost';

-- ---------------------------------------------------------------------
-- 4. REVOKE demonstration (the grant exists on the ROLE, not on the user)
-- ---------------------------------------------------------------------
REVOKE UPDATE ON library_lab.* FROM 'hms_clinician';

-- ---------------------------------------------------------------------
-- 5. PRIVILEGE VERIFICATION (screenshots)
-- ---------------------------------------------------------------------
SHOW GRANTS FOR 'hms_report'@'localhost';
SHOW GRANTS FOR 'hms_app'@'localhost';
SHOW GRANTS FOR 'hms_readonly'@'%';

SELECT GRANTEE, TABLE_SCHEMA, PRIVILEGE_TYPE
FROM information_schema.SCHEMA_PRIVILEGES
WHERE TABLE_SCHEMA = 'library_lab'
ORDER BY GRANTEE, PRIVILEGE_TYPE;

SELECT GRANTEE, TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, PRIVILEGE_TYPE
FROM information_schema.COLUMN_PRIVILEGES
WHERE TABLE_SCHEMA = 'library_lab';

SELECT User AS grantee, Db AS schema_name, Routine_name, Routine_type, Proc_priv
FROM mysql.procs_priv
WHERE Db = 'library_lab'
ORDER BY Routine_name;

SELECT USER, HOST, account_locked FROM mysql.user
WHERE USER LIKE 'hms_%' ORDER BY USER;

-- >>> END 05_security.sql

-- =====================================================================
-- >>> BEGIN 06_lab_queries.sql
-- =====================================================================

-- =====================================================================
-- HIMS / library_lab -- 06_lab_queries.sql
-- COURSE LAB COVERAGE (every item required on library_lab):
--   A SELECT queries                     B Joins and aggregates
--   C UNION and NOT                     D INTERSECT and EXCEPT
--   E Subqueries with IN / NOT IN       F SOME and ALL comparisons
--   G Derived tables and CTEs           H Views and foreign keys
--   I Constraints and privileges        J Programmability + validation
-- All statements are READ-ONLY except the deliberately commented examples.
-- =====================================================================
USE library_lab;

-- =====================================================================
-- A. SELECT QUERIES ON library_lab
-- =====================================================================
-- A1 Projection, WHERE, LIKE, ORDER BY, LIMIT
SELECT patient_no, CONCAT(first_name, ' ', last_name) AS patient_name,
       blood_type, phone, registered_at
FROM patients
WHERE last_name LIKE 'S%' OR last_name LIKE 'J%'
ORDER BY registered_at DESC
LIMIT 8;

-- A2 DISTINCT + computed expressions
SELECT DISTINCT severity FROM medical_records ORDER BY severity;
SELECT p.patient_no, p.date_of_birth, fn_patient_age(p.date_of_birth) AS age,
       CASE WHEN fn_patient_age(p.date_of_birth) >= 65 THEN 'SENIOR'
            WHEN fn_patient_age(p.date_of_birth) < 18  THEN 'MINOR'
            ELSE 'ADULT' END AS age_group,
       UPPER(p.blood_type) AS blood_group
FROM patients p ORDER BY age DESC;

-- A3 BETWEEN, IN, IS NULL, IS NOT NULL, pattern matching
SELECT m.med_code, m.med_name, m.unit_price, m.stock_qty
FROM medicines m
WHERE m.unit_price BETWEEN 0.50 AND 3.50
  AND m.category IN ('Antihypertensive','Analgesic','Antibiotic')
ORDER BY m.unit_price, m.med_name;

SELECT order_id, result_value, result_dt, status
FROM lab_orders
WHERE result_value IS NULL OR result_dt IS NULL
ORDER BY ordered_dt;

-- =====================================================================
-- B. JOINS AND AGGREGATES ON library_lab
-- =====================================================================
-- B1 INNER JOIN (three tables)
SELECT a.appointment_id, a.appointment_dt,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       CONCAT(s.first_name, ' ', s.last_name) AS doctor_name,
       d.specialization, a.status
FROM appointments a
JOIN patients p ON p.patient_id = a.patient_id
JOIN doctors  d ON d.doctor_id  = a.doctor_id
JOIN staff    s ON s.staff_id   = d.staff_id
ORDER BY a.appointment_dt;

-- B2 LEFT JOIN (keep patients even without admissions)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       COUNT(ad.admission_id) AS admissions,
       COALESCE(SUM(b.daily_rate * (DATEDIFF(COALESCE(ad.discharge_dt, NOW()), ad.admit_dt) + 1)), 0) AS estimated_bed_charges
FROM patients p
LEFT JOIN admissions ad ON ad.patient_id = p.patient_id
LEFT JOIN beds b        ON b.bed_id = ad.bed_id
GROUP BY p.patient_id, p.first_name, p.last_name
ORDER BY admissions DESC, patient_name;

-- B3 RIGHT JOIN + aggregate
SELECT w.ward_name, COUNT(b.bed_id) AS beds_installed,
       MIN(b.daily_rate) AS min_rate, MAX(b.daily_rate) AS max_rate,
       ROUND(AVG(b.daily_rate), 2) AS avg_rate
FROM beds b
RIGHT JOIN wards w ON w.ward_id = b.ward_id
GROUP BY w.ward_id, w.ward_name;

-- B4 SELF JOIN (patients sharing a blood group)
SELECT CONCAT(p1.first_name, ' ', p1.last_name) AS patient_a,
       CONCAT(p2.first_name, ' ', p2.last_name) AS patient_b,
       p1.blood_type
FROM patients p1
JOIN patients p2 ON p2.blood_type = p1.blood_type AND p2.patient_id > p1.patient_id
ORDER BY p1.blood_type, patient_a;

-- B5 CROSS JOIN (small dimension product)
SELECT dep.dept_name, t.ward_type
FROM departments dep
CROSS JOIN (SELECT 'ICU' AS ward_type UNION ALL SELECT 'GENERAL' UNION ALL SELECT 'PEDIATRIC') t
WHERE dep.department_id <= 3
ORDER BY dep.dept_name, t.ward_type;

-- B6 GROUP BY, HAVING, all five aggregates, WITH ROLLUP
SELECT d.specialization,
       COUNT(a.appointment_id) AS appointments,
       SUM(a.status = 'COMPLETED') AS completed,
       MIN(a.appointment_dt) AS first_visit,
       MAX(a.appointment_dt) AS last_visit,
       ROUND(AVG(d.consultation_fee), 2) AS avg_fee
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.specialization WITH ROLLUP;

SELECT dep.dept_name, COUNT(s.staff_id) AS staff_count,
       ROUND(AVG(s.salary), 2) AS avg_salary, SUM(s.salary) AS payroll
FROM departments dep JOIN staff s ON s.department_id = dep.department_id
GROUP BY dep.dept_name
HAVING COUNT(s.staff_id) >= 2 AND SUM(s.salary) > 15000
ORDER BY payroll DESC;

-- =====================================================================
-- C. UNION AND NOT ON library_lab
-- =====================================================================
-- C1 UNION (duplicate elimination across two entity sets)
SELECT CONCAT(s.first_name, ' ', s.last_name) AS person_name,
       'DOCTOR' AS person_type, dep.dept_name AS context_value
FROM doctors d
JOIN staff s ON s.staff_id = d.staff_id
JOIN departments dep ON dep.department_id = s.department_id
UNION
SELECT CONCAT(p.first_name, ' ', p.last_name), 'PATIENT', p.blood_type
FROM patients p
ORDER BY person_type, person_name;

-- C2 UNION ALL (keeps every row, no deduplication)
SELECT 'COMPLETED_APPOINTMENTS' AS metric, COUNT(*) AS metric_value FROM appointments WHERE status = 'COMPLETED'
UNION ALL SELECT 'COMPLETED_LAB_ORDERS', COUNT(*) FROM lab_orders WHERE status = 'COMPLETED'
UNION ALL SELECT 'PAID_BILLS', COUNT(*) FROM billings WHERE payment_status = 'PAID'
UNION ALL SELECT 'OCCUPIED_BEDS', COUNT(*) FROM beds WHERE status = 'OCCUPIED';

-- C3 NOT IN / NOT EXISTS / NOT LIKE / NOT BETWEEN / NOT (predicate)
SELECT p.patient_no, CONCAT(p.first_name, ' ', p.last_name) AS patient_name, p.blood_type
FROM patients p
WHERE p.patient_id NOT IN (SELECT ad.patient_id FROM admissions ad)
  AND p.blood_type NOT LIKE 'O%'
  AND NOT (p.date_of_birth BETWEEN '1940-01-01' AND '1959-12-31')
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.patient_id = p.patient_id AND a.status = 'CANCELLED')
ORDER BY p.patient_no;

-- C4 UNION combined with NOT logic
SELECT 'NO_ADMISSION' AS category, p.patient_no AS code
FROM patients p
WHERE NOT EXISTS (SELECT 1 FROM admissions ad WHERE ad.patient_id = p.patient_id)
UNION
SELECT 'NO_APPOINTMENT', p.patient_no
FROM patients p
WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.patient_id = p.patient_id)
ORDER BY category, code;

-- =====================================================================
-- D. INTERSECT AND EXCEPT ON library_lab
-- MySQL < 8.0.31 has no INTERSECT / EXCEPT keywords, so the portable
-- equivalents (JOIN / NOT EXISTS) are executed; native syntax is shown
-- in comments for MySQL 8.0.31+ and is discussed in the report.
-- =====================================================================
-- D1 INTERSECT : patients who BOTH have an appointment AND an admission
-- Native (8.0.31+): SELECT patient_id FROM appointments INTERSECT SELECT patient_id FROM admissions;
SELECT DISTINCT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name
FROM patients p
JOIN appointments a  ON a.patient_id  = p.patient_id
JOIN admissions  ad  ON ad.patient_id = p.patient_id
ORDER BY p.patient_id;

-- D1b INTERSECT expressed with IN + EXISTS
SELECT p.patient_id, p.patient_no
FROM patients p
WHERE p.patient_id IN (SELECT patient_id FROM appointments)
  AND EXISTS (SELECT 1 FROM admissions ad WHERE ad.patient_id = p.patient_id);

-- D2 EXCEPT : patients with an appointment BUT NO admission
-- Native (8.0.31+): SELECT patient_id FROM appointments EXCEPT SELECT patient_id FROM admissions;
SELECT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient_name
FROM patients p
WHERE EXISTS (SELECT 1 FROM appointments a WHERE a.patient_id = p.patient_id)
  AND NOT EXISTS (SELECT 1 FROM admissions ad WHERE ad.patient_id = p.patient_id)
ORDER BY p.patient_id;

-- D2b EXCEPT via LEFT JOIN ... IS NULL (anti-join)
SELECT DISTINCT a.patient_id
FROM appointments a
LEFT JOIN admissions ad ON ad.patient_id = a.patient_id
WHERE ad.admission_id IS NULL
ORDER BY a.patient_id;

-- D3 EXCEPT on a second domain: medicines never prescribed
SELECT m.medicine_id, m.med_name, m.stock_qty
FROM medicines m
WHERE NOT EXISTS (SELECT 1 FROM prescription_items pi WHERE pi.medicine_id = m.medicine_id)
ORDER BY m.medicine_id;

-- =====================================================================
-- E. SUBQUERIES WITH IN AND NOT IN ON library_lab
-- =====================================================================
-- E1 IN (non-correlated subquery)
SELECT bill_no, patient_id, total_amount, payment_status
FROM billings
WHERE patient_id IN (SELECT patient_id FROM admissions WHERE status = 'DISCHARGED')
ORDER BY total_amount DESC;

-- E2 NOT IN (NULL-safe: subquery column is NOT NULL by design)
SELECT CONCAT(first_name, ' ', last_name) AS patient_name, phone
FROM patients
WHERE patient_id NOT IN (SELECT patient_id FROM lab_orders)
ORDER BY patient_name;

-- E3 Scalar subquery in the SELECT list + correlated subquery
SELECT b.bill_no, b.total_amount,
       (SELECT COALESCE(SUM(pay.amount), 0) FROM payments pay WHERE pay.bill_id = b.bill_id) AS paid,
       b.total_amount - (SELECT COALESCE(SUM(pay.amount), 0) FROM payments pay WHERE pay.bill_id = b.bill_id) AS balance
FROM billings b ORDER BY b.bill_id;

-- E4 Correlated EXISTS / NOT EXISTS
SELECT d.doctor_id, d.specialization
FROM doctors d
WHERE EXISTS (SELECT 1 FROM appointments a
              WHERE a.doctor_id = d.doctor_id AND a.status = 'COMPLETED')
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.doctor_id = d.doctor_id AND a.status = 'NO_SHOW');

-- E5 IN with a subquery over a view (views + subqueries combined)
SELECT patient_no, patient_name, age
FROM v_patient_directory
WHERE patient_id IN (SELECT patient_id FROM v_bill_balance WHERE balance > 0);

-- =====================================================================
-- F. SOME AND ALL COMPARISONS ON library_lab
-- =====================================================================
-- F1 > ALL : medicines more expensive than every antihypertensive
SELECT med_name, unit_price
FROM medicines
WHERE unit_price > ALL (SELECT unit_price FROM medicines WHERE category = 'Antihypertensive')
ORDER BY unit_price;

-- F2 < SOME : medicines cheaper than at least one expensive lab test
SELECT med_name, unit_price
FROM medicines
WHERE unit_price < SOME (SELECT price FROM lab_tests WHERE price > 100)
ORDER BY unit_price DESC;

-- F3 = ANY (SOME synonym)
SELECT doctor_id, specialization, consultation_fee
FROM doctors
WHERE doctor_id = ANY (SELECT DISTINCT doctor_id FROM appointments WHERE status = 'COMPLETED')
ORDER BY doctor_id;

-- F4 >= ALL : doctor(s) charging the maximum consultation fee
SELECT doctor_id, specialization, consultation_fee
FROM doctors
WHERE consultation_fee >= ALL (SELECT consultation_fee FROM doctors);

-- F5 < ALL with an aggregate-free subquery
SELECT test_name, price FROM lab_tests
WHERE price < ALL (SELECT unit_price FROM medicines WHERE category = 'Bronchodilator');

-- =====================================================================
-- G. DERIVED TABLES AND CTEs ON library_lab
-- =====================================================================
-- G1 Derived table in FROM
SELECT x.specialization, x.visits, ROUND(x.avg_fee, 2) AS avg_fee
FROM (SELECT d.specialization, COUNT(*) AS visits, AVG(d.consultation_fee) AS avg_fee
      FROM doctors d JOIN appointments a ON a.doctor_id = d.doctor_id
      GROUP BY d.specialization) AS x
WHERE x.visits >= 2
ORDER BY x.visits DESC;

-- G2 Derived table joined to a base table
SELECT p.patient_no, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       t.bill_count, t.total_billed
FROM patients p
JOIN (SELECT patient_id, COUNT(*) AS bill_count, SUM(total_amount) AS total_billed
      FROM billings GROUP BY patient_id) AS t
  ON t.patient_id = p.patient_id
ORDER BY t.total_billed DESC;

-- G3 Simple CTE
WITH dept_payroll AS (
  SELECT dep.dept_name, COUNT(s.staff_id) AS staff_count, SUM(s.salary) AS payroll
  FROM departments dep LEFT JOIN staff s ON s.department_id = dep.department_id
  GROUP BY dep.dept_name
)
SELECT dept_name, staff_count, payroll,
       ROUND(payroll / NULLIF(staff_count, 0), 2) AS avg_salary
FROM dept_payroll
ORDER BY payroll DESC;

-- G4 Multiple CTEs referencing each other
WITH completed_appts AS (
  SELECT doctor_id, COUNT(*) AS done FROM appointments
  WHERE status = 'COMPLETED' GROUP BY doctor_id
),
severe_cases AS (
  SELECT doctor_id, COUNT(*) AS severe FROM medical_records
  WHERE severity = 'SEVERE' GROUP BY doctor_id
)
SELECT d.doctor_id, d.specialization,
       COALESCE(c.done, 0)   AS completed_appointments,
       COALESCE(s.severe, 0) AS severe_cases
FROM doctors d
LEFT JOIN completed_appts c ON c.doctor_id = d.doctor_id
LEFT JOIN severe_cases    s ON s.doctor_id = d.doctor_id
ORDER BY completed_appointments DESC;

-- G5 Recursive CTE (12-month revenue calendar)
WITH RECURSIVE months AS (
  SELECT 1 AS m
  UNION ALL
  SELECT m + 1 FROM months WHERE m < 12
)
SELECT mo.m AS month_no,
       COUNT(b.bill_id) AS bills,
       COALESCE(SUM(b.total_amount), 0) AS billed_amount
FROM months mo
LEFT JOIN billings b
  ON MONTH(b.bill_date) = mo.m AND YEAR(b.bill_date) = 2026
GROUP BY mo.m
ORDER BY mo.m;

-- =====================================================================
-- H. VIEWS AND FOREIGN KEYS ON library_lab
-- =====================================================================
-- H1 Reading from views
SELECT * FROM v_patient_directory WHERE age >= 60 ORDER BY age DESC;
SELECT * FROM v_doctor_profile ORDER BY consultation_fee DESC;
SELECT * FROM v_doctor_workload;
SELECT * FROM v_bill_balance WHERE balance > 0 ORDER BY balance DESC;
SELECT * FROM v_prescription_detail ORDER BY line_total DESC;
SELECT * FROM v_lab_results WHERE status = 'COMPLETED';
SELECT * FROM v_bed_occupancy;

-- H2 View definitions
SELECT TABLE_NAME, VIEW_DEFINITION
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'library_lab'
ORDER BY TABLE_NAME;

-- H3 Foreign key inventory with referential actions
SELECT kcu.CONSTRAINT_NAME, kcu.TABLE_NAME, kcu.COLUMN_NAME,
       kcu.REFERENCED_TABLE_NAME, kcu.REFERENCED_COLUMN_NAME,
       rc.UPDATE_RULE, rc.DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE kcu
LEFT JOIN information_schema.REFERENTIAL_CONSTRAINTS rc
  ON rc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
 AND rc.CONSTRAINT_NAME   = kcu.CONSTRAINT_NAME
 AND rc.TABLE_NAME        = kcu.TABLE_NAME
WHERE kcu.CONSTRAINT_SCHEMA = 'library_lab'
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY kcu.TABLE_NAME, kcu.CONSTRAINT_NAME;

-- H4 Physical DDL of a child table (shows FK clauses)
SHOW CREATE TABLE appointments;

-- =====================================================================
-- I. CONSTRAINTS AND PRIVILEGES ON library_lab
-- =====================================================================
-- I1 Complete constraint inventory (PK, UNIQUE, FK, CHECK)
SELECT tc.TABLE_NAME, tc.CONSTRAINT_NAME, tc.CONSTRAINT_TYPE, cc.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
LEFT JOIN information_schema.CHECK_CONSTRAINTS cc
  ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
 AND cc.CONSTRAINT_NAME   = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'library_lab'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_TYPE, tc.CONSTRAINT_NAME;

-- I2 Generated columns and default-based integrity
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'library_lab' AND EXTRA LIKE '%GENERATED%'
ORDER BY TABLE_NAME, COLUMN_NAME;

-- I3 Privilege inventory
SHOW GRANTS;
SELECT GRANTEE, TABLE_SCHEMA, PRIVILEGE_TYPE, IS_GRANTABLE
FROM information_schema.SCHEMA_PRIVILEGES
WHERE TABLE_SCHEMA = 'library_lab';
SELECT GRANTEE, TABLE_NAME, COLUMN_NAME, PRIVILEGE_TYPE
FROM information_schema.COLUMN_PRIVILEGES
WHERE TABLE_SCHEMA = 'library_lab';

-- =====================================================================
-- J. PROGRAMMABILITY + FINAL VALIDATION
-- =====================================================================
CALL sp_patient_timeline(1);
CALL sp_available_beds();
CALL sp_medicine_reorder();
CALL sp_department_summary('Cardiology');
SELECT fn_patient_age('1958-04-11') AS sample_age,
       fn_bill_balance(4) AS outstanding_on_bill_4,
       fn_stock_status(9) AS stock_status_med_9;

SELECT
 (SELECT COUNT(*) FROM information_schema.TABLES
   WHERE TABLE_SCHEMA='library_lab' AND TABLE_TYPE='BASE TABLE') AS base_tables,
 (SELECT COUNT(*) FROM information_schema.TABLES
   WHERE TABLE_SCHEMA='library_lab' AND TABLE_TYPE='VIEW') AS views,
 (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
   WHERE CONSTRAINT_SCHEMA='library_lab' AND CONSTRAINT_TYPE='FOREIGN KEY') AS foreign_keys,
 (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
   WHERE CONSTRAINT_SCHEMA='library_lab' AND CONSTRAINT_TYPE='CHECK') AS check_constraints,
 (SELECT COUNT(*) FROM information_schema.ROUTINES
   WHERE ROUTINE_SCHEMA='library_lab') AS routines,
 (SELECT COUNT(*) FROM information_schema.TRIGGERS
   WHERE TRIGGER_SCHEMA='library_lab') AS triggers,
 (SELECT COUNT(*) FROM audit_log) AS audit_events;

-- >>> END 06_lab_queries.sql

