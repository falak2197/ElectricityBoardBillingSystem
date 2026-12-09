-- ============================================================================
-- File:        02_meters_tariffs_readings.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines schema for meters, tariff plans, and monthly readings.
-- Tables:      - Meters
--              - Tariff_Plans
--              - Meter_Readings
-- Execution:   Run AFTER 01_areas_consumers.sql (Step 3 of 9).
-- Owner:       Member 2 — Meter, Tariff & Meter Reading Management
-- ============================================================================

USE discom_billing_system;

-- ----------------------------------------------------------------------------
-- Table 3: Tariff_Plans
-- Description: Stores tariff categories, fixed charges, and rate slabs/units.
-- Suggested attributes to finalize in relational schema:
--   tariff_id (PK), tariff_code (UNIQUE), plan_name, consumer_category,
--   fixed_charge, rate_per_unit / slab definitions, effective_from, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 2): Add CREATE TABLE Tariff_Plans (...) statement below.


-- ----------------------------------------------------------------------------
-- Table 4: Meters
-- Description: Stores electricity meter devices assigned to consumers.
-- Suggested attributes to finalize in relational schema:
--   meter_id (PK), meter_serial_no (UNIQUE), consumer_id (FK -> Consumers),
--   tariff_id (FK -> Tariff_Plans), installation_date, meter_status, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 2): Add CREATE TABLE Meters (...) statement below.


-- ----------------------------------------------------------------------------
-- Table 5: Meter_Readings
-- Description: Stores periodic/monthly meter readings and units consumed.
-- Suggested attributes to finalize in relational schema:
--   reading_id (PK), meter_id (FK -> Meters), billing_month, billing_year,
--   reading_date, previous_reading, current_reading, units_consumed, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 2): Add CREATE TABLE Meter_Readings (...) statement below.


-- ----------------------------------------------------------------------------
-- Optional Indexes / Constraints
-- ----------------------------------------------------------------------------
-- TODO (Member 2): Add CHECK constraints (e.g., current_reading >= previous_reading),
-- unique reading constraints per meter/billing cycle, and indexes here.
