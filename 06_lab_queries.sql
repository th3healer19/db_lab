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

-- I4 Constraint-violation examples (commented: they MUST return errors).
--    Uncomment one at a time in Workbench to capture the error message.
-- INSERT INTO payments (bill_id, payment_date, amount) VALUES (1, '2026-12-22', 0.00);      -- ck_pay_amount
-- INSERT INTO patients (patient_no, first_name, last_name, date_of_birth, registered_at)
--   VALUES ('PT-000001', 'Dup', 'Patient', '1990-01-01', '2026-01-01');                     -- UNIQUE patient_no
-- INSERT INTO appointments (patient_id, doctor_id, appointment_dt) VALUES (999, 1, NOW());  -- FK fk_appt_patient
-- UPDATE medicines SET unit_price = -1 WHERE medicine_id = 1;                               -- ck_med_price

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
