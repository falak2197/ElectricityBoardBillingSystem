-- ============================================================================
-- File:        01_areas_consumers.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines schema for distribution areas and electricity consumers.
-- Tables:      - Areas
--              - Consumers
-- Execution:   Run AFTER 00_create_database.sql (Step 2 of 9).
-- Owner:       Member 1 — Consumer & Area Management
-- ============================================================================

USE discom_billing_system;

-- ----------------------------------------------------------------------------
-- Table 1: Areas
-- Description: Stores distribution areas/zones managed by the DISCOM.
-- Suggested attributes to finalize in relational schema:
--   area_id (PK), area_code (UNIQUE), area_name, city/district, zone, etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 1): Add CREATE TABLE Areas (...) statement below.


-- ----------------------------------------------------------------------------
-- Table 2: Consumers
-- Description: Stores registered electricity consumer details and area mapping.
-- Suggested attributes to finalize in relational schema:
--   consumer_id (PK), consumer_number (UNIQUE), full_name, address, phone,
--   email, connection_type, connection_status, area_id (FK -> Areas), etc.
-- ----------------------------------------------------------------------------
-- TODO (Member 1): Add CREATE TABLE Consumers (...) statement below.


-- ----------------------------------------------------------------------------
-- Optional Indexes / Constraints
-- ----------------------------------------------------------------------------
-- TODO (Member 1): Add any additional indexes or ALTER TABLE constraints here.
