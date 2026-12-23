-- =====================================================================
-- HIMS / library_lab -- 02_programmability.sql
-- Views, stored functions, stored procedures, triggers, scheduled event.
-- NOTE for MySQL Workbench: every routine/trigger body is a SINGLE statement,
-- so no DELIMITER command is needed. Paste/run the whole file in one tab.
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
