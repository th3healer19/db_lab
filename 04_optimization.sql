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
SELECT p.patient_no, CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       a.appointment_dt, a.status
FROM appointments a
JOIN patients p ON p.patient_id = a.patient_id
WHERE a.status = 'COMPLETED'
  AND a.appointment_dt BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY a.appointment_dt DESC;

EXPLAIN
SELECT d.specialization, COUNT(*) AS visits,
       ROUND(AVG(d.consultation_fee), 2) AS avg_fee
FROM doctors d
JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.specialization;

-- MySQL 8.0.18+ alternative (uncomment if your server supports it):
-- EXPLAIN ANALYZE SELECT * FROM v_bill_balance WHERE balance > 0;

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
  -- Uncomment ONE line at a time to reproduce the error in MySQL Workbench:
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
