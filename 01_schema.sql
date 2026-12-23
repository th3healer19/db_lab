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
