-- ============================================================================
-- File:        00_create_database.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Creates and selects the main MySQL database for the project.
-- Execution:   Run FIRST (Step 1 of 9) in MySQL Workbench.
-- Owner:       Shared (All Team Members)
-- ============================================================================

-- Optional: Uncomment the line below ONLY during a full clean reset in development
-- DROP DATABASE IF EXISTS discom_billing_system;

CREATE DATABASE IF NOT EXISTS discom_billing_system
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE discom_billing_system;

-- Verify active database
SELECT DATABASE() AS active_database;
