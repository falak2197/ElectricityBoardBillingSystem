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
-- Meters: Devices assigned to registered consumers.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Meters (
    meter_id          INT          NOT NULL AUTO_INCREMENT,
    meter_number      VARCHAR(30)  NOT NULL,
    consumer_id       INT          NOT NULL,
    installation_date DATE         NOT NULL,
    meter_type        VARCHAR(30)  NOT NULL,
    meter_status      VARCHAR(10)  NOT NULL DEFAULT 'Active',

    CONSTRAINT pk_meters PRIMARY KEY (meter_id),
    CONSTRAINT uq_meters_number UNIQUE (meter_number),
    CONSTRAINT fk_meters_consumer FOREIGN KEY (consumer_id)
        REFERENCES Consumers (consumer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_meters_number_nonempty CHECK (CHAR_LENGTH(TRIM(meter_number)) > 0),
    CONSTRAINT chk_meters_type_nonempty CHECK (CHAR_LENGTH(TRIM(meter_type)) > 0),
    CONSTRAINT chk_meters_status CHECK (meter_status IN ('Active', 'Inactive')),

    INDEX idx_meters_consumer_id (consumer_id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


-- ----------------------------------------------------------------------------
-- Tariff_Plans: Rates by consumer category and effective dates.
-- A NULL effective_to means the plan is open-ended. Both date bounds are
-- inclusive. Lookup uses the latest effective_from if plans overlap.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Tariff_Plans (
    tariff_id      INT            NOT NULL AUTO_INCREMENT,
    tariff_name    VARCHAR(100)   NOT NULL,
    consumer_type  VARCHAR(20)    NOT NULL,
    rate_per_unit  DECIMAL(8, 2)  NOT NULL,
    fixed_charge   DECIMAL(10, 2) NOT NULL,
    effective_from DATE           NOT NULL,
    effective_to   DATE           NULL,

    CONSTRAINT pk_tariff_plans PRIMARY KEY (tariff_id),
    CONSTRAINT uq_tariff_plans_type_start UNIQUE (consumer_type, effective_from),
    CONSTRAINT chk_tariff_plans_name_nonempty CHECK (CHAR_LENGTH(TRIM(tariff_name)) > 0),
    CONSTRAINT chk_tariff_plans_consumer_type
        CHECK (consumer_type IN ('Domestic', 'Commercial', 'Industrial')),
    CONSTRAINT chk_tariff_plans_rate CHECK (rate_per_unit >= 0),
    CONSTRAINT chk_tariff_plans_fixed_charge CHECK (fixed_charge >= 0),
    CONSTRAINT chk_tariff_plans_dates CHECK (effective_to IS NULL OR effective_to >= effective_from)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


-- ----------------------------------------------------------------------------
-- Meter_Readings: Cumulative readings and their generated consumption in kWh.
-- Requires MySQL 8.0.16+ for enforced CHECK constraints and functional indexes.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Meter_Readings (
    reading_id       INT            NOT NULL AUTO_INCREMENT,
    meter_id         INT            NOT NULL,
    reading_date     DATE           NOT NULL,
    previous_reading DECIMAL(12, 2) NOT NULL,
    current_reading  DECIMAL(12, 2) NOT NULL,
    units_consumed   DECIMAL(12, 2) GENERATED ALWAYS AS (current_reading - previous_reading) STORED,

    CONSTRAINT pk_meter_readings PRIMARY KEY (reading_id),
    CONSTRAINT fk_meter_readings_meter FOREIGN KEY (meter_id)
        REFERENCES Meters (meter_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_meter_readings_previous CHECK (previous_reading >= 0),
    CONSTRAINT chk_meter_readings_current CHECK (current_reading >= previous_reading),

    -- The month key includes the year, so later years can use the same month.
    UNIQUE INDEX uq_meter_readings_month (meter_id, (EXTRACT(YEAR_MONTH FROM reading_date))),
    INDEX idx_meter_readings_date (reading_date)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
