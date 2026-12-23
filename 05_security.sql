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
