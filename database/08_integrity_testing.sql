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
-- Error 1452 Foreign key constraint fails, Error 3819 Check constraint violated).

-- ============================================================================
-- TEST GROUP 1: Primary Key & Unique Constraint Tests
-- ============================================================================
-- TODO: Test duplicate consumer_number, meter_serial_no, bill_number, etc.


-- ============================================================================
-- TEST GROUP 2: Foreign Key & Referential Integrity Tests
-- ============================================================================
-- TODO: Test inserting Consumers with invalid area_id, Bills with invalid
-- reading_id, Payments with invalid bill_id, and DELETE/UPDATE behavior.


-- ============================================================================
-- TEST GROUP 3: Domain & CHECK Constraint Tests
-- ============================================================================
-- TODO: Test negative units/amounts, current_reading < previous_reading,
-- invalid payment_mode / status values, and due_date < bill_date.


-- ============================================================================
-- TEST GROUP 4: Business Logic & Consistency Checks
-- ============================================================================
-- TODO: Add verification SELECT queries checking that:
--   - Every generated bill matches its reading's units_consumed
--   - Total payments per bill do not exceed expected rules (or flag overpayments)
--   - Outstanding dues = total_amount - SUM(amount_paid)
