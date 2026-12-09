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
-- TODO (Members 1-3): Test duplicate consumer_number, meter_serial_no, bill_number, etc.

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
-- TODO (Members 1-3): Test inserting Consumers with invalid area_id, Bills with
-- invalid reading_id, and DELETE/UPDATE behavior on parent tables.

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
-- TODO (Members 1-3): Test negative units/amounts, current_reading < previous_reading,
-- and due_date < bill_date.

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
-- TODO (Member 3): Add verification SELECT query checking that every generated
-- bill matches its reading's units_consumed.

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
