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
--              and applicable tariff plans. Retains consumer_id, tariff_id,
--              units_billed, energy_charges, and fixed_charges as historical
--              invoice snapshots so future tariff/category edits do not alter
--              previously issued bills.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Bills (
    bill_id        INT            NOT NULL AUTO_INCREMENT,
    bill_number    VARCHAR(30)    NOT NULL,
    consumer_id    INT            NOT NULL,
    reading_id     INT            NOT NULL,
    tariff_id      INT            NOT NULL,
    bill_date      DATE           NOT NULL,
    due_date       DATE           NOT NULL,
    units_billed   DECIMAL(12, 2) NOT NULL,
    energy_charges DECIMAL(10, 2) NOT NULL,
    fixed_charges  DECIMAL(10, 2) NOT NULL,
    tax_amount     DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_amount   DECIMAL(10, 2) GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED,
    bill_status    VARCHAR(20)    NOT NULL DEFAULT 'Issued',

    -- Primary Key: Referenced by Member 4 (Payments.bill_id)
    CONSTRAINT pk_bills PRIMARY KEY (bill_id),

    -- Unique Constraints:
    --   uq_bills_number enforces a unique DISCOM invoice number per bill.
    --   uq_bills_reading enforces 1:1 billing per meter reading (and thus at most
    --   one bill per meter per billing month, since Meter_Readings is monthly-unique).
    CONSTRAINT uq_bills_number UNIQUE (bill_number),
    CONSTRAINT uq_bills_reading UNIQUE (reading_id),

    -- Foreign Keys:
    --   ON DELETE RESTRICT preserves billing and audit integrity.
    --   ON UPDATE CASCADE keeps parent key updates consistent.
    CONSTRAINT fk_bills_consumer FOREIGN KEY (consumer_id)
        REFERENCES Consumers (consumer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_bills_reading FOREIGN KEY (reading_id)
        REFERENCES Meter_Readings (reading_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_bills_tariff FOREIGN KEY (tariff_id)
        REFERENCES Tariff_Plans (tariff_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    -- Domain & CHECK Constraints (MySQL 8.0.16+)
    CONSTRAINT chk_bills_number_nonempty CHECK (CHAR_LENGTH(TRIM(bill_number)) > 0),
    CONSTRAINT chk_bills_due_date CHECK (due_date >= bill_date),
    CONSTRAINT chk_bills_units_nonneg CHECK (units_billed >= 0),
    CONSTRAINT chk_bills_energy_nonneg CHECK (energy_charges >= 0),
    CONSTRAINT chk_bills_fixed_nonneg CHECK (fixed_charges >= 0),
    CONSTRAINT chk_bills_tax_nonneg CHECK (tax_amount >= 0),
    CONSTRAINT chk_bills_total_nonneg CHECK (total_amount >= 0),
    CONSTRAINT chk_bills_status CHECK (bill_status IN ('Draft', 'Issued', 'Cancelled')),

    -- Supporting Indexes for billing lookups and reporting
    INDEX idx_bills_consumer_id (consumer_id),
    INDEX idx_bills_tariff_id (tariff_id),
    INDEX idx_bills_bill_date (bill_date),
    INDEX idx_bills_due_date (due_date),
    INDEX idx_bills_status (bill_status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
