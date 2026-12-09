-- ============================================================================
-- File:        07_queries.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Contains core CRUD, operational, analytical, and reporting
--              SQL queries for all system modules.
-- Execution:   Run AFTER 06_views.sql (Step 8 of 9).
-- Owner:       Shared (Each member writes queries in their assigned section)
-- ============================================================================

USE discom_billing_system;

-- ============================================================================
-- SECTION 1: Member 1 — Consumer & Area Management Queries
-- Scope: Consumer CRUD queries, area-wise consumer reports
-- ============================================================================
-- TODO (Member 1): Add INSERT/SELECT/UPDATE/DELETE queries for Consumers and
-- aggregation queries for area-wise consumer counts and connection status.


-- ============================================================================
-- SECTION 2: Member 2 — Meter, Tariff & Reading Management Queries
-- Scope: Meter assignments, tariff lookups, monthly consumption calculations
-- ============================================================================
-- TODO (Member 2): Add queries to calculate units consumed, identify high
-- consumption meters, and inspect tariff plan usage.


-- ============================================================================
-- SECTION 3: Member 3 — Bill Generation & Billing Management Queries
-- Scope: Bill generation logic, electricity charge calculations, monthly reports
-- ============================================================================
-- TODO (Member 3): Add queries for generating/calculating bill amounts from
-- meter readings and tariffs, and generating monthly billing reports.


-- ============================================================================
-- SECTION 4: Member 4 — Payment Management & Outstanding Dues Queries
-- Scope: Payment recording, outstanding dues, revenue & unpaid bill reports
-- ============================================================================
-- TODO (Member 4): Add queries to record payments, compute remaining balance
-- per bill/consumer, list unpaid/overdue bills, and summarize collected revenue.
