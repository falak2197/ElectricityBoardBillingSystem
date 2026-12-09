-- ============================================================================
-- File:        04_payments.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines schema for bill payments and dues settlement tracking.
-- Tables:      - Payments
-- Execution:   Run AFTER 03_bills.sql (Step 5 of 9).
-- Owner:       Member 4 — Payment Management & Outstanding Dues
-- ============================================================================

USE discom_billing_system;

-- ----------------------------------------------------------------------------
-- Table 7: Payments
-- Description: Stores payment transactions made against electricity bills.
-- Suggested attributes to finalize in relational schema:
--   payment_id (PK), transaction_ref (UNIQUE), bill_id (FK -> Bills),
--   payment_date, amount_paid, payment_mode, payment_status, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 4): Add CREATE TABLE Payments (...) statement below.


-- ----------------------------------------------------------------------------
-- Optional Indexes / Constraints
-- ----------------------------------------------------------------------------
-- TODO (Member 4): Add CHECK constraints (e.g., amount_paid > 0) and
-- indexes for payment lookup and outstanding dues calculation here.
