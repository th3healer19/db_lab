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
