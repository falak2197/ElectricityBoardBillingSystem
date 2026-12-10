-- ============================================================================
-- File:        08_integrity_testing.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Tests primary keys, foreign keys, UNIQUE constraints, CHECK
--              constraints, NOT NULL rules, and business rule validations.
-- Execution:   Run LAST (Step 9 of 9) after 07_queries.sql.
-- Owner:       Shared (All Team Members — Data Integrity Testing)
-- ============================================================================

USE discom_billing_system;

-- Note: For negative tests (testing that invalid inserts/updates are rejected),
-- document the expected MySQL error code (e.g., Error 1062 Duplicate entry,
-- Error 1048 Column cannot be null, Error 1452 Foreign key constraint fails,
-- Error 1451 Cannot delete/update parent row, Error 3819 Check constraint violated).
--
-- Execution Safety Note for MySQL Workbench:
--   - Positive tests run inside START TRANSACTION ... ROLLBACK using isolated IDs
--     (901, 902) so existing sample data is preserved and no test rows remain.
--   - Negative tests are intentionally commented out so running the full script
--     (00 -> 08) in Workbench does not halt on expected constraint errors.
--     To verify a negative test, highlight/uncomment that block and run it.

-- ============================================================================
-- SECTION 1: Member 1 — Areas & Consumers Integrity Tests
-- ============================================================================

-- ----------------------------------------------------------------------------
-- AREAS TABLE TESTS (Tests 1 - 6)
-- ----------------------------------------------------------------------------

-- Test 1 [POSITIVE]: Valid area insertion
-- Expected Result: ACCEPTED (1 row affected), then undone cleanly via ROLLBACK.
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (901, 'Dharampeth Test Zone', 'Nagpur', '440010');
SELECT * FROM Areas WHERE area_id = 901;
ROLLBACK;

-- Test 2 [NEGATIVE]: Duplicate primary key (Areas.area_id = 1 already exists)
-- Expected Result: REJECTED — Error 1062 (23000): Duplicate entry '1' for key 'areas.PRIMARY'
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (1, 'Duplicate PK Area', 'Mumbai', '400099');
ROLLBACK;
*/

-- Test 3 [NEGATIVE]: Duplicate unique area location (uq_areas_location)
-- Note: The approved Areas schema (01_areas_consumers.sql) does not include an
-- area_code column; uniqueness is enforced on (area_name, city, pincode).
-- Expected Result: REJECTED — Error 1062 (23000): Duplicate entry for key 'areas.uq_areas_location'
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (902, 'Andheri West', 'Mumbai', '400053');
ROLLBACK;
*/

-- Test 4 [NEGATIVE]: NULL area_name (violates NOT NULL constraint)
-- Expected Result: REJECTED — Error 1048 (23000): Column 'area_name' cannot be null
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (902, NULL, 'Nagpur', '440010');
ROLLBACK;
*/

-- Test 5 [NEGATIVE]: NULL city (violates NOT NULL constraint)
-- Expected Result: REJECTED — Error 1048 (23000): Column 'city' cannot be null
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (902, 'Dharampeth Test Zone', NULL, '440010');
ROLLBACK;
*/

-- Test 6 [NEGATIVE]: NULL pincode (violates NOT NULL constraint)
-- Expected Result: REJECTED — Error 1048 (23000): Column 'pincode' cannot be null
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (902, 'Dharampeth Test Zone', 'Nagpur', NULL);
ROLLBACK;
*/

-- ----------------------------------------------------------------------------
-- CONSUMERS TABLE TESTS (Tests 7 - 15)
-- ----------------------------------------------------------------------------

-- Test 7 [POSITIVE]: Valid consumer insertion (isolated area + consumer transaction)
-- Expected Result: ACCEPTED (1 row affected in Areas, 1 row affected in Consumers),
--                  then undone cleanly via ROLLBACK.
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (901, 'Dharampeth Test Zone', 'Nagpur', '440010');
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    901, 'Test Consumer Alpha', 'Plot 12, Test Road, Dharampeth',
    '+91-9899990901', 'test.alpha@example.in', '2025-01-10', 'Domestic', 901
);
SELECT * FROM Consumers WHERE consumer_id = 901;
ROLLBACK;

-- Test 8 [NEGATIVE]: Duplicate consumer_id (Primary Key = 1 already exists)
-- Expected Result: REJECTED — Error 1062 (23000): Duplicate entry '1' for key 'consumers.PRIMARY'
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    1, 'Duplicate Consumer PK', 'Plot 20, Test Lane',
    '+91-9899990902', 'dup.pk@example.in', '2025-01-10', 'Domestic', 1
);
ROLLBACK;
*/

-- Test 9 [NEGATIVE]: Duplicate phone_number (uq_consumers_phone)
-- Expected Result: REJECTED — Error 1062 (23000): Duplicate entry '+91-9820110001' for key 'consumers.uq_consumers_phone'
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Duplicate Phone Consumer', 'Plot 21, Test Lane',
    '+91-9820110001', 'unique.email.902@example.in', '2025-01-10', 'Domestic', 1
);
ROLLBACK;
*/

-- Test 10 [NEGATIVE]: Duplicate email (uq_consumers_email)
-- Expected Result: REJECTED — Error 1062 (23000): Duplicate entry 'aarav.kulkarni@example.in' for key 'consumers.uq_consumers_email'
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Duplicate Email Consumer', 'Plot 22, Test Lane',
    '+91-9899990903', 'aarav.kulkarni@example.in', '2025-01-10', 'Commercial', 1
);
ROLLBACK;
*/

-- Test 11 [NEGATIVE]: NULL consumer_name (violates NOT NULL constraint)
-- Expected Result: REJECTED — Error 1048 (23000): Column 'consumer_name' cannot be null
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, NULL, 'Plot 23, Test Lane',
    '+91-9899990904', 'null.name@example.in', '2025-01-10', 'Domestic', 1
);
ROLLBACK;
*/

-- Test 12 [NEGATIVE]: NULL connection_date (violates NOT NULL constraint)
-- Expected Result: REJECTED — Error 1048 (23000): Column 'connection_date' cannot be null
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Null Date Consumer', 'Plot 24, Test Lane',
    '+91-9899990905', 'null.date@example.in', NULL, 'Domestic', 1
);
ROLLBACK;
*/

-- Test 13 [NEGATIVE]: Invalid area_id (9999 does not exist in Areas)
-- Expected Result: REJECTED — Error 1452 (23000): Cannot add or update a child row:
--                  a foreign key constraint fails (fk_consumers_area)
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Invalid Area Consumer', 'Plot 25, Test Lane',
    '+91-9899990906', 'invalid.area@example.in', '2025-01-10', 'Domestic', 9999
);
ROLLBACK;
*/

-- Test 14 [NEGATIVE]: Invalid consumer_type ('Agricultural' violates chk_consumers_type)
-- Expected Result: REJECTED — Error 3819 (HY000): Check constraint 'chk_consumers_type' is violated.
/*
START TRANSACTION;
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Invalid Type Consumer', 'Plot 26, Test Lane',
    '+91-9899990907', 'invalid.type@example.in', '2025-01-10', 'Agricultural', 1
);
ROLLBACK;
*/

-- Test 15 [NEGATIVE]: Attempt to delete an area that has associated consumers
-- Uses isolated area 902 + consumer 902 inside a transaction so project data is never at risk.
-- Expected Result: REJECTED — Error 1451 (23000): Cannot delete or update a parent row:
--                  a foreign key constraint fails (fk_consumers_area, ON DELETE RESTRICT)
/*
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (902, 'Isolated Restrict Test Area', 'Nagpur', '440011');
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    902, 'Isolated Restrict Test Consumer', 'Plot 27, Test Lane',
    '+91-9899990908', 'restrict.test@example.in', '2025-01-10', 'Industrial', 902
);
DELETE FROM Areas WHERE area_id = 902;
ROLLBACK;
*/

-- Test 16 [POSITIVE]: Valid consumer update (updates address and consumer_type)
-- Expected Result: ACCEPTED (1 row updated in Consumers), then undone cleanly via ROLLBACK.
START TRANSACTION;
INSERT INTO Areas (area_id, area_name, city, pincode)
VALUES (901, 'Dharampeth Test Zone', 'Nagpur', '440010');
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES (
    901, 'Test Consumer Alpha', 'Plot 12, Test Road, Dharampeth',
    '+91-9899990901', 'test.alpha@example.in', '2025-01-10', 'Domestic', 901
);
UPDATE Consumers
SET address       = 'Plot 45, Updated Avenue, Dharampeth',
    consumer_type = 'Commercial'
WHERE consumer_id = 901;
SELECT consumer_id, consumer_name, address, consumer_type
FROM Consumers
WHERE consumer_id = 901;
ROLLBACK;

-- Post-test verification: confirm clean state (no leftover test IDs 901/902, 0 orphan FKs)
SELECT
    (SELECT COUNT(*) FROM Areas) AS total_areas,
    (SELECT COUNT(*) FROM Consumers) AS total_consumers,
    (SELECT COUNT(*) FROM Areas WHERE area_id IN (901, 902)) AS leftover_test_areas,
    (SELECT COUNT(*) FROM Consumers WHERE consumer_id IN (901, 902)) AS leftover_test_consumers,
    (SELECT COUNT(*) FROM Consumers c LEFT JOIN Areas a ON c.area_id = a.area_id WHERE a.area_id IS NULL) AS orphan_consumers;

-- ============================================================================
-- SECTION 2: Member 2 — Meter, Tariff & Reading Integrity Tests
-- ============================================================================

-- TC-2.01: Sample reading 9 generates 250.00 kWh (expect PASS).
SELECT
    reading_id,
    previous_reading,
    current_reading,
    units_consumed,
    CASE WHEN units_consumed = 250.00 THEN 'PASS' ELSE 'FAIL' END AS test_result
FROM Meter_Readings
WHERE reading_id = 9;

-- TC-2.02: Reject a duplicate meter number (Error 1062, uq_meters_number).
/*
START TRANSACTION;
INSERT INTO Meters (meter_number, consumer_id, installation_date, meter_type)
VALUES ('DS-MTR-001', 1, '2025-11-01', 'Digital');
ROLLBACK;
*/

-- TC-2.03: Reject a meter with no parent consumer (Error 1452, fk_meters_consumer).
/*
START TRANSACTION;
INSERT INTO Meters (meter_number, consumer_id, installation_date, meter_type)
VALUES ('DS-MTR-TEST', 99999, '2025-11-01', 'Digital');
ROLLBACK;
*/

-- TC-2.04: Reject a reading with no parent meter (Error 1452, fk_meter_readings_meter).
/*
START TRANSACTION;
INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
VALUES (99999, '2026-01-31', 0.00, 25.00);
ROLLBACK;
*/

-- TC-2.05: Reject a second December reading dated December 15 for meter 1,
-- which already has a December 31 reading (Error 1062, uq_meter_readings_month).
/*
START TRANSACTION;
INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
VALUES (1, '2025-12-15', 1450.00, 1500.00);
ROLLBACK;
*/

-- TC-2.06: Reject a negative previous reading (Error 3819, chk_meter_readings_previous).
/*
START TRANSACTION;
INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
VALUES (1, '2026-01-31', -1.00, 5.00);
ROLLBACK;
*/

-- TC-2.07: Reject a current reading below its previous value (Error 3819, chk_meter_readings_current).
/*
START TRANSACTION;
INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
VALUES (1, '2026-01-31', 1700.00, 1699.00);
ROLLBACK;
*/

-- TC-2.08: Reject a tariff end date before its start date (Error 3819, chk_tariff_plans_dates).
/*
START TRANSACTION;
INSERT INTO Tariff_Plans (tariff_name, consumer_type, rate_per_unit, fixed_charge, effective_from, effective_to)
VALUES ('Test tariff', 'Domestic', 6.00, 100.00, '2026-06-01', '2026-05-31');
ROLLBACK;
*/

-- TC-2.09: Reject a negative per-unit tariff rate (Error 3819, chk_tariff_plans_rate).
/*
START TRANSACTION;
INSERT INTO Tariff_Plans (tariff_name, consumer_type, rate_per_unit, fixed_charge, effective_from)
VALUES ('Test tariff', 'Domestic', -1.00, 100.00, '2026-06-01');
ROLLBACK;
*/

-- TC-2.10: Reject a negative fixed tariff charge (Error 3819, chk_tariff_plans_fixed_charge).
/*
START TRANSACTION;
INSERT INTO Tariff_Plans (tariff_name, consumer_type, rate_per_unit, fixed_charge, effective_from)
VALUES ('Test tariff', 'Domestic', 6.00, -1.00, '2026-06-01');
ROLLBACK;
*/

-- ============================================================================
-- TEST GROUP 1: Primary Key & Unique Constraint Tests
-- ============================================================================
-- TODO (Members 1-2): See Sections 1 & 2 above for Areas, Consumers, Meters,
-- Tariff_Plans, and Meter_Readings tests.

-- ----------------------------------------------------------------------------
-- Member 3 — Bills Integrity Tests (Group 1: PK & UNIQUE Constraints)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-3.01 [POSITIVE]
-- Description:  Valid bill insertion referencing isolated test reading 901.
-- Expected:     ACCEPTED (1 row inserted in Meter_Readings, 1 row in Bills),
--               then rolled back cleanly without modifying sample data.
-- MySQL Error:  N/A (Positive test)
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-901', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
SELECT bill_id, bill_number, units_billed, energy_charges, fixed_charges, tax_amount, total_amount, bill_status
FROM Bills
WHERE bill_id = 901;
ROLLBACK;

-- Test Case ID: TC-3.02 [NEGATIVE]
-- Description:  Reject duplicate Primary Key (bill_id = 1 already exists in Bills).
-- Expected:     INSERT fails on PRIMARY KEY pk_bills.
-- MySQL Error:  Error 1062 (23000) — Duplicate entry '1' for key 'bills.PRIMARY'
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    1, 'BILL-TEST-DUP-PK', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.03 [NEGATIVE]
-- Description:  Reject duplicate bill_number violating UNIQUE constraint uq_bills_number.
-- Expected:     INSERT fails because 'BILL-202512-0001' already exists.
-- MySQL Error:  Error 1062 (23000) — Duplicate entry 'BILL-202512-0001' for key 'bills.uq_bills_number'
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-202512-0001', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.04 [NEGATIVE]
-- Description:  Reject duplicate reading_id violating UNIQUE constraint uq_bills_reading
--               (prevents generating two bills for the same meter reading).
-- Expected:     INSERT fails because reading_id = 1 is already billed (bill_id = 8).
-- MySQL Error:  Error 1062 (23000) — Duplicate entry '1' for key 'bills.uq_bills_reading'
/*
START TRANSACTION;
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-DUP-READ', 1, 1, 1,
    '2025-12-02', '2025-12-17', 220.00, 1210.00, 90.00, 60.50, 'Issued'
);
ROLLBACK;
*/

-- ----------------------------------------------------------------------------
-- Member 4 — Payment Integrity Tests (Group 1)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-4.01
-- Description:  Reject duplicate Primary Key (`payment_id`) in `Payments`.
-- Expected:     INSERT fails because `payment_id = 1` already exists in `Payments`.
-- MySQL Error:  Error 1062 (23000) — Duplicate entry '1' for key 'Payments.PRIMARY'
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (payment_id, bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (1, 7, '2026-04-01', 500.00, 'UPI', 'TXN-TEST-DUP-PK-01');

-- Test Case ID: TC-4.02
-- Description:  Reject duplicate `transaction_ref` violating UNIQUE constraint
--               `uq_payments_transaction_ref`.
-- Expected:     INSERT fails because 'TXN-UPI-202601-0001' is already recorded.
-- MySQL Error:  Error 1062 (23000) — Duplicate entry 'TXN-UPI-202601-0001' for key 'Payments.uq_payments_transaction_ref'
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, '2026-04-01', 500.00, 'UPI', 'TXN-UPI-202601-0001');


-- ============================================================================
-- TEST GROUP 2: Foreign Key & Referential Integrity Tests
-- ============================================================================
-- TODO (Members 1-2): See Sections 1 & 2 above for Consumers, Meters, and
-- Meter_Readings foreign key tests.

-- ----------------------------------------------------------------------------
-- Member 3 — Bills Integrity Tests (Group 2: Foreign Keys & Referential Integrity)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-3.05 [NEGATIVE]
-- Description:  Reject invalid reading_id (99999) violating FOREIGN KEY fk_bills_reading.
-- Expected:     INSERT fails because reading_id = 99999 does not exist in Meter_Readings.
-- MySQL Error:  Error 1452 (23000) — Cannot add or update a child row: a foreign key constraint fails (fk_bills_reading)
/*
START TRANSACTION;
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-BAD-READ', 1, 99999, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.06 [NEGATIVE]
-- Description:  Reject invalid tariff_id (99999) violating FOREIGN KEY fk_bills_tariff.
-- Expected:     INSERT fails because tariff_id = 99999 does not exist in Tariff_Plans.
-- MySQL Error:  Error 1452 (23000) — Cannot add or update a child row: a foreign key constraint fails (fk_bills_tariff)
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-BAD-TARIFF', 1, 901, 99999,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.07 [NEGATIVE]
-- Description:  Reject invalid consumer_id (99999) violating FOREIGN KEY fk_bills_consumer.
-- Expected:     INSERT fails because consumer_id = 99999 does not exist in Consumers.
-- MySQL Error:  Error 1452 (23000) — Cannot add or update a child row: a foreign key constraint fails (fk_bills_consumer)
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-BAD-CONS', 99999, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- ----------------------------------------------------------------------------
-- Member 4 — Payment Integrity Tests (Group 2)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-4.03
-- Description:  Reject payment referencing a nonexistent `bill_id` violating
--               FOREIGN KEY `fk_payments_bill`.
-- Expected:     INSERT fails because `bill_id = 99999` does not exist in `Bills`.
-- MySQL Error:  Error 1452 (23000) — Cannot add or update a child row: a foreign key constraint fails
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (99999, '2026-04-01', 500.00, 'Cash', 'TXN-TEST-BAD-FK-01');
--
-- Note (ON DELETE RESTRICT verification): Attempting `DELETE FROM Bills WHERE bill_id = 1;`
-- while payments exist for `bill_id = 1` will also fail with MySQL Error 1451 (23000).


-- ============================================================================
-- TEST GROUP 3: Domain & CHECK Constraint Tests
-- ============================================================================
-- TODO (Members 1-2): See Sections 1 & 2 above for Consumers, Tariff_Plans,
-- and Meter_Readings CHECK constraint tests.

-- ----------------------------------------------------------------------------
-- Member 3 — Bills Integrity Tests (Group 3: NOT NULL & CHECK Constraints)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-3.08 [NEGATIVE]
-- Description:  Reject NULL required values (e.g., bill_number = NULL, bill_date = NULL).
-- Expected:     INSERT fails because mandatory Bills columns are NOT NULL.
-- MySQL Error:  Error 1048 (23000) — Column 'bill_number' cannot be null
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, NULL, 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.09 [NEGATIVE]
-- Description:  Reject negative units_billed violating chk_bills_units_nonneg.
-- Expected:     INSERT fails because units_billed >= 0 is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_units_nonneg' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-NEG-UNIT', 1, 901, 2,
    '2026-02-01', '2026-02-16', -10.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.10 [NEGATIVE]
-- Description:  Reject negative energy_charges violating chk_bills_energy_nonneg.
-- Expected:     INSERT fails because energy_charges >= 0 is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_energy_nonneg' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-NEG-ENG', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, -100.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.11 [NEGATIVE]
-- Description:  Reject negative fixed_charges violating chk_bills_fixed_nonneg.
-- Expected:     INSERT fails because fixed_charges >= 0 is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_fixed_nonneg' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-NEG-FIX', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, -50.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.12 [NEGATIVE]
-- Description:  Reject negative tax_amount violating chk_bills_tax_nonneg.
-- Expected:     INSERT fails because tax_amount >= 0 is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_tax_nonneg' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-NEG-TAX', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, -5.00, 'Issued'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.13 [NEGATIVE]
-- Description:  Reject unsupported bill_status ('Pending') violating chk_bills_status.
-- Expected:     INSERT fails because bill_status must be Draft, Issued, or Cancelled.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_status' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-BAD-STAT', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Pending'
);
ROLLBACK;
*/

-- Test Case ID: TC-3.14 [NEGATIVE]
-- Description:  Reject due_date earlier than bill_date violating chk_bills_due_date.
-- Expected:     INSERT fails because due_date >= bill_date is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_bills_due_date' is violated
/*
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-BAD-DUE', 1, 901, 2,
    '2026-02-16', '2026-02-01', 150.00, 900.00, 100.00, 45.00, 'Issued'
);
ROLLBACK;
*/

-- ----------------------------------------------------------------------------
-- Member 4 — Payment Integrity Tests (Group 3)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-4.04
-- Description:  Reject negative `amount_paid` violating `chk_payments_amount_positive`.
-- Expected:     INSERT fails because `amount_paid > 0` CHECK constraint is violated.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_payments_amount_positive' is violated
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, '2026-04-01', -250.00, 'UPI', 'TXN-TEST-NEG-AMT-01');

-- Test Case ID: TC-4.05
-- Description:  Reject zero `amount_paid` violating `chk_payments_amount_positive`.
-- Expected:     INSERT fails because `amount_paid` must be strictly greater than 0.
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_payments_amount_positive' is violated
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, '2026-04-01', 0.00, 'Cash', 'TXN-TEST-ZERO-AMT-01');

-- Test Case ID: TC-4.06
-- Description:  Reject unsupported `payment_mode` violating `chk_payments_payment_mode`.
-- Expected:     INSERT fails because 'Crypto' is not in ('UPI', 'Cash', 'Card', 'Net Banking').
-- MySQL Error:  Error 3819 (HY000) — Check constraint 'chk_payments_payment_mode' is violated
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, '2026-04-01', 500.00, 'Crypto', 'TXN-TEST-BAD-MODE-01');

-- Test Case ID: TC-4.07
-- Description:  Reject NULL `payment_date` violating NOT NULL constraint.
-- Expected:     INSERT fails because `payment_date` cannot be NULL.
-- MySQL Error:  Error 1048 (23000) — Column 'payment_date' cannot be null
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, NULL, 500.00, 'UPI', 'TXN-TEST-NULL-DATE-01');

-- Test Case ID: TC-4.08
-- Description:  Reject NULL `amount_paid` violating NOT NULL constraint.
-- Expected:     INSERT fails because `amount_paid` cannot be NULL.
-- MySQL Error:  Error 1048 (23000) — Column 'amount_paid' cannot be null
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (7, '2026-04-01', NULL, 'Card', 'TXN-TEST-NULL-AMT-01');


-- ============================================================================
-- TEST GROUP 4: Business Logic & Consistency Checks
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Member 3 — Bills Integrity Tests (Group 4: Lifecycle, Defaults & Consistency)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-3.15 [POSITIVE]
-- Description:  Valid UPDATE operation (transition Draft bill to Issued and extend due_date).
-- Expected:     UPDATE succeeds (1 row affected), then rolled back cleanly.
-- MySQL Error:  N/A (Positive test)
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-UPD-901', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Draft'
);
UPDATE Bills
SET bill_status = 'Issued',
    due_date    = '2026-02-20'
WHERE bill_id = 901;
SELECT bill_id, bill_number, due_date, bill_status
FROM Bills
WHERE bill_id = 901;
ROLLBACK;

-- Test Case ID: TC-3.16 [POSITIVE]
-- Description:  Valid DELETE operation where FK dependencies permit (isolated bill
--               with zero payments). Note: deleting a paid bill (e.g., bill_id = 1)
--               is blocked by fk_payments_bill (ON DELETE RESTRICT, Error 1451).
-- Expected:     DELETE removes bill_id = 901 cleanly; 0 rows remain, then rolled back.
-- MySQL Error:  N/A (Positive test)
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, bill_status
) VALUES (
    901, 'BILL-TEST-DEL-901', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00, 45.00, 'Draft'
);
DELETE FROM Bills WHERE bill_id = 901;
SELECT COUNT(*) AS remaining_test_bill_rows FROM Bills WHERE bill_id = 901;
ROLLBACK;

-- Test Case ID: TC-3.17 [POSITIVE]
-- Description:  Default bill_status ('Issued'), default tax_amount (0.00), and
--               STORED generated total_amount verification when omitted on INSERT.
-- Expected:     bill_status defaults to 'Issued', tax_amount defaults to 0.00,
--               and total_amount equals energy_charges + fixed_charges + tax_amount.
-- MySQL Error:  N/A (Positive test)
START TRANSACTION;
INSERT INTO Meter_Readings (reading_id, meter_id, reading_date, previous_reading, current_reading)
VALUES (901, 1, '2026-01-31', 1700.00, 1850.00);
INSERT INTO Bills (
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges
) VALUES (
    901, 'BILL-TEST-DEF-901', 1, 901, 2,
    '2026-02-01', '2026-02-16', 150.00, 900.00, 100.00
);
SELECT
    bill_id,
    tax_amount,
    total_amount,
    bill_status,
    CASE
        WHEN bill_status = 'Issued' AND tax_amount = 0.00 AND total_amount = 1000.00
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result
FROM Bills
WHERE bill_id = 901;
ROLLBACK;

-- Test Case ID: TC-3.18 [POSITIVE]
-- Description:  Verify all Bills foreign keys (consumer_id, reading_id, tariff_id)
--               reference valid parent rows with zero orphans.
-- Expected:     0 orphan rows returned; reconciliation returns 'PASS'.
-- MySQL Error:  N/A (Executable verification query)
SELECT
    COUNT(*) AS total_bills,
    SUM(CASE WHEN c.consumer_id IS NULL THEN 1 ELSE 0 END) AS orphan_consumers,
    SUM(CASE WHEN r.reading_id IS NULL THEN 1 ELSE 0 END)  AS orphan_readings,
    SUM(CASE WHEN t.tariff_id IS NULL THEN 1 ELSE 0 END)   AS orphan_tariffs,
    CASE
        WHEN SUM(CASE WHEN c.consumer_id IS NULL OR r.reading_id IS NULL OR t.tariff_id IS NULL THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS fk_integrity_result
FROM Bills AS b
LEFT JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
LEFT JOIN Meter_Readings AS r
    ON b.reading_id = r.reading_id
LEFT JOIN Tariff_Plans AS t
    ON b.tariff_id = t.tariff_id;

-- Test Case ID: TC-3.19 [POSITIVE]
-- Description:  Verify no duplicate reading_id has been billed, every bill's
--               units_billed matches Meter_Readings.units_consumed, consumer_id
--               matches Meters.consumer_id, tariff matches consumer_type & reading
--               effective dates, and charge math matches stored totals.
-- Expected:     duplicate_readings = 0, mismatched_bills = 0, test_result = 'PASS'.
-- MySQL Error:  N/A (Executable verification query)
SELECT
    COUNT(*) AS total_bills_checked,
    (COUNT(*) - COUNT(DISTINCT b.reading_id)) AS duplicate_readings,
    SUM(
        CASE
            WHEN b.units_billed <> r.units_consumed
              OR b.consumer_id <> m.consumer_id
              OR t.consumer_type <> c.consumer_type
              OR r.reading_date < t.effective_from
              OR (t.effective_to IS NOT NULL AND r.reading_date > t.effective_to)
              OR b.energy_charges <> ROUND(b.units_billed * t.rate_per_unit, 2)
              OR b.fixed_charges <> t.fixed_charge
              OR b.total_amount <> (b.energy_charges + b.fixed_charges + b.tax_amount)
            THEN 1 ELSE 0
        END
    ) AS mismatched_bills,
    CASE
        WHEN (COUNT(*) - COUNT(DISTINCT b.reading_id)) = 0
         AND SUM(
                CASE
                    WHEN b.units_billed <> r.units_consumed
                      OR b.consumer_id <> m.consumer_id
                      OR t.consumer_type <> c.consumer_type
                      OR r.reading_date < t.effective_from
                      OR (t.effective_to IS NOT NULL AND r.reading_date > t.effective_to)
                      OR b.energy_charges <> ROUND(b.units_billed * t.rate_per_unit, 2)
                      OR b.fixed_charges <> t.fixed_charge
                      OR b.total_amount <> (b.energy_charges + b.fixed_charges + b.tax_amount)
                    THEN 1 ELSE 0
                END
             ) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS billing_consistency_result
FROM Bills AS b
INNER JOIN Meter_Readings AS r
    ON b.reading_id = r.reading_id
INNER JOIN Meters AS m
    ON r.meter_id = m.meter_id
INNER JOIN Consumers AS c
    ON m.consumer_id = c.consumer_id
INNER JOIN Tariff_Plans AS t
    ON b.tariff_id = t.tariff_id;

-- ----------------------------------------------------------------------------
-- Member 4 — Payment Integrity Tests (Group 4)
-- ----------------------------------------------------------------------------

-- Test Case ID: TC-4.09
-- Description:  Reject attempted overpayment against a bill (cumulative payments
--               exceeding `Bills.total_amount`) via `trg_payments_prevent_overpayment_ins`.
--               Provisional assumption: Bill #1 has `total_amount = 1250.00` and is
--               already fully paid (1250.00). Adding 100.00 exceeds `total_amount`.
-- Expected:     INSERT fails and prevents negative outstanding dues.
-- MySQL Error:  Error 1644 (45000) — Overpayment rejected: cumulative payments cannot exceed bill total_amount.
-- SQL Statement (commented out so script executes safely):
-- INSERT INTO Payments (bill_id, payment_date, amount_paid, payment_mode, transaction_ref)
-- VALUES (1, '2026-04-01', 100.00, 'UPI', 'TXN-TEST-OVERPAY-01');

-- Test Case ID: TC-4.10
-- Description:  Verify outstanding dues calculation consistency across `Bills`,
--               `Payments`, and `vw_outstanding_dues`.
-- Expected:     1. Zero bills have negative outstanding dues (`Overpaid (Invalid)`).
--               2. Formula `total_amount - total_paid = outstanding_amount` holds
--                  for every bill and overall DISCOM summary returns 'PASS'.
-- MySQL Error:  N/A (Executable verification SELECT queries)

-- TC-4.10a: Check for any bill with negative outstanding dues or mismatched formula (expect 0 rows)
SELECT
    v.bill_id,
    v.total_amount,
    v.total_paid,
    v.outstanding_amount,
    v.payment_status
FROM vw_outstanding_dues v
WHERE v.outstanding_amount < 0
   OR v.outstanding_amount <> (v.total_amount - v.total_paid)
   OR v.payment_status = 'Overpaid (Invalid)';

-- TC-4.10b: Overall DISCOM reconciliation check (expected test_result = 'PASS')
SELECT
    COUNT(*) AS total_bills_checked,
    COALESCE(SUM(v.total_amount), 0.00) AS sum_bill_totals,
    COALESCE(SUM(v.total_paid), 0.00) AS sum_payments_via_view,
    MAX(p_raw.raw_total) AS sum_payments_raw,
    COALESCE(SUM(v.outstanding_amount), 0.00) AS sum_outstanding_dues,
    CASE
        WHEN COALESCE(SUM(v.total_paid), 0.00) = MAX(p_raw.raw_total)
         AND COALESCE(SUM(v.outstanding_amount), 0.00) = (COALESCE(SUM(v.total_amount), 0.00) - COALESCE(SUM(v.total_paid), 0.00))
         AND COALESCE(SUM(CASE WHEN v.outstanding_amount < 0 THEN 1 ELSE 0 END), 0) = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result
FROM vw_outstanding_dues v
CROSS JOIN (
    SELECT COALESCE(SUM(p.amount_paid), 0.00) AS raw_total
    FROM Payments p
) p_raw;
