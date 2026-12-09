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
--              Created before Consumers because Consumers.area_id references
--              Areas.area_id.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Areas (
    area_id    INT          NOT NULL AUTO_INCREMENT,
    area_name  VARCHAR(100) NOT NULL,
    city       VARCHAR(100) NOT NULL,
    pincode    VARCHAR(10)  NOT NULL,

    -- Primary Key: Surrogate identifier for each distribution area
    CONSTRAINT pk_areas PRIMARY KEY (area_id),

    -- Unique Constraint: Prevents duplicate area entries for the same locality, city, and pincode
    CONSTRAINT uq_areas_location UNIQUE (area_name, city, pincode),

    -- Check Constraints: Reject blank/whitespace-only names and enforce numeric pincodes (5-10 digits)
    CONSTRAINT chk_areas_name_nonempty CHECK (CHAR_LENGTH(TRIM(area_name)) > 0),
    CONSTRAINT chk_areas_city_nonempty CHECK (CHAR_LENGTH(TRIM(city)) > 0),
    CONSTRAINT chk_areas_pincode_format CHECK (pincode REGEXP '^[0-9]{5,10}$'),

    -- Supporting Index: Speeds up city-wise area filtering and reports
    INDEX idx_areas_city (city)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


-- ----------------------------------------------------------------------------
-- Table 2: Consumers
-- Description: Stores registered electricity consumer accounts and maps each
--              consumer to a distribution area in Areas.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Consumers (
    consumer_id     INT          NOT NULL AUTO_INCREMENT,
    consumer_name   VARCHAR(100) NOT NULL,
    address         VARCHAR(255) NOT NULL,
    phone_number    VARCHAR(15)  NOT NULL,
    email           VARCHAR(100) NULL,
    connection_date DATE         NOT NULL,
    consumer_type   VARCHAR(20)  NOT NULL,
    area_id         INT          NOT NULL,

    -- Primary Key: Surrogate identifier referenced by Member 2 (Meters) and Member 3 (Bills)
    CONSTRAINT pk_consumers PRIMARY KEY (consumer_id),

    -- Unique Constraints: Prevent duplicate phone numbers and duplicate non-null emails
    CONSTRAINT uq_consumers_phone UNIQUE (phone_number),
    CONSTRAINT uq_consumers_email UNIQUE (email),

    -- Foreign Key: Links each consumer to a valid distribution area.
    -- ON DELETE RESTRICT blocks deleting an area while consumers are assigned to it.
    -- ON UPDATE CASCADE propagates any primary key update from Areas to Consumers.
    CONSTRAINT fk_consumers_area FOREIGN KEY (area_id)
        REFERENCES Areas (area_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    -- Check Constraints: Enforce non-empty strings, valid contact formats, and allowed consumer categories
    CONSTRAINT chk_consumers_name_nonempty CHECK (CHAR_LENGTH(TRIM(consumer_name)) > 0),
    CONSTRAINT chk_consumers_address_nonempty CHECK (CHAR_LENGTH(TRIM(address)) > 0),
    CONSTRAINT chk_consumers_phone_format CHECK (phone_number REGEXP '^[0-9+ -]{7,15}$'),
    CONSTRAINT chk_consumers_email_format CHECK (email IS NULL OR email LIKE '%_@_%._%'),
    CONSTRAINT chk_consumers_type CHECK (consumer_type IN ('Domestic', 'Commercial', 'Industrial')),

    -- Supporting Indexes: Accelerate area-based joins/aggregations and consumer-type lookups
    INDEX idx_consumers_area_id (area_id),
    INDEX idx_consumers_type (consumer_type)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
