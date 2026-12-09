-- ============================================================================
-- File:        03_bills.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines schema for generated monthly electricity bills.
-- Tables:      - Bills
-- Execution:   Run AFTER 02_meters_tariffs_readings.sql (Step 4 of 9).
-- Owner:       Member 3 — Bill Generation & Billing Management
-- ============================================================================

USE discom_billing_system;

-- ----------------------------------------------------------------------------
-- Table 6: Bills
-- Description: Stores monthly electricity bills calculated from meter readings
--              and applicable tariff plans.
-- Suggested attributes to finalize in relational schema:
--   bill_id (PK), bill_number (UNIQUE), consumer_id (FK -> Consumers),
--   reading_id (FK -> Meter_Readings), tariff_id (FK -> Tariff_Plans),
--   bill_date, due_date, units_billed, energy_charges, fixed_charges,
--   taxes_or_surcharge, total_amount, bill_status, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 3): Add CREATE TABLE Bills (...) statement below.


-- ----------------------------------------------------------------------------
-- Optional Indexes / Constraints
-- ----------------------------------------------------------------------------
-- TODO (Member 3): Add CHECK constraints (e.g., total_amount >= 0,
-- due_date >= bill_date), UNIQUE constraints, and indexes here.
