-- ============================================================================
-- File:        04_payments.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines schema for bill payments and dues settlement tracking.
-- Tables:      - Payments
-- Triggers:    - trg_payments_prevent_overpayment_ins
--              - trg_payments_prevent_overpayment_upd
-- Execution:   Run AFTER 03_bills.sql (Step 5 of 9).
-- Owner:       Member 4 — Payment Management & Outstanding Dues
-- ============================================================================
-- INTEGRATION DEPENDENCY (Member 3 — Bills Table):
--   Member 3's `03_bills.sql` is currently a placeholder. This script assumes
--   that `Bills` will be created before running this script with at least:
--     - `bill_id`      INT (Primary Key, matching `Payments.bill_id`)
--     - `total_amount` DECIMAL(10, 2) (or compatible numeric type)
--   Please confirm `Bills.bill_id` data type/signedness and `Bills.total_amount`
--   column name with Member 3 before executing the full pipeline in Workbench.
-- ============================================================================

USE discom_billing_system;

-- ----------------------------------------------------------------------------
-- Table 7: Payments
-- Description: Stores completed/successful payment transactions made against
--              electricity bills.
-- Design Note: A separate `payment_status` column is intentionally omitted
--              from `Payments` because every row in this table represents a
--              recorded successful payment transaction. Bill-level settlement
--              status ('Fully Paid', 'Partially Paid', 'Unpaid') is derived
--              dynamically in `vw_outstanding_dues` (06_views.sql) and queries.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Payments (
    payment_id      INT             NOT NULL AUTO_INCREMENT,
    bill_id         INT             NOT NULL,
    payment_date    DATE            NOT NULL,
    amount_paid     DECIMAL(10, 2)  NOT NULL,
    payment_mode    VARCHAR(20)     NOT NULL,
    transaction_ref VARCHAR(50)     NOT NULL,

    -- Primary Key & Unique Constraints
    CONSTRAINT pk_payments
        PRIMARY KEY (payment_id),
    CONSTRAINT uq_payments_transaction_ref
        UNIQUE (transaction_ref),

    -- Foreign Key Constraint (Provisional dependency on Member 3's Bills table)
    -- ON DELETE RESTRICT prevents deleting a bill that already has payments,
    -- preserving the financial audit trail.
    CONSTRAINT fk_payments_bill
        FOREIGN KEY (bill_id)
        REFERENCES Bills (bill_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    -- Domain / CHECK Constraints (MySQL 8.0.16+)
    CONSTRAINT chk_payments_amount_positive
        CHECK (amount_paid > 0),
    CONSTRAINT chk_payments_payment_mode
        CHECK (payment_mode IN ('UPI', 'Cash', 'Card', 'Net Banking'))
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Indexes for Payment Lookups, Revenue Reporting & Dues Calculation
-- ----------------------------------------------------------------------------
-- Speeds up bill-wise payment history and SUM(amount_paid) GROUP BY bill_id
CREATE INDEX idx_payments_bill_id
    ON Payments (bill_id);

-- Speeds up date-range filters and monthly revenue reports
CREATE INDEX idx_payments_payment_date
    ON Payments (payment_date);

-- Speeds up payment-mode collection breakdowns
CREATE INDEX idx_payments_payment_mode
    ON Payments (payment_mode);

-- ----------------------------------------------------------------------------
-- Triggers to Prevent Overpayment / Negative Outstanding Dues
-- ----------------------------------------------------------------------------
-- Note: MySQL CHECK constraints cannot query another table (`Bills`), so
-- BEFORE INSERT and BEFORE UPDATE triggers enforce that cumulative payments
-- for a bill never exceed `Bills.total_amount`.
-- If `NEW.bill_id` does not exist in `Bills`, `v_bill_total` remains NULL and
-- the trigger exits so the FOREIGN KEY (`fk_payments_bill`) raises Error 1452.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_payments_prevent_overpayment_ins;
DROP TRIGGER IF EXISTS trg_payments_prevent_overpayment_upd;

DELIMITER //

CREATE TRIGGER trg_payments_prevent_overpayment_ins
BEFORE INSERT ON Payments
FOR EACH ROW
BEGIN
    DECLARE v_bill_total DECIMAL(10, 2);
    DECLARE v_total_paid DECIMAL(10, 2);

    SET v_bill_total = (
        SELECT total_amount
        FROM Bills
        WHERE bill_id = NEW.bill_id
    );

    IF v_bill_total IS NOT NULL THEN
        SELECT COALESCE(SUM(amount_paid), 0.00)
        INTO v_total_paid
        FROM Payments
        WHERE bill_id = NEW.bill_id;

        IF (v_total_paid + NEW.amount_paid) > v_bill_total THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Overpayment rejected: cumulative payments cannot exceed bill total_amount.';
        END IF;
    END IF;
END//

CREATE TRIGGER trg_payments_prevent_overpayment_upd
BEFORE UPDATE ON Payments
FOR EACH ROW
BEGIN
    DECLARE v_bill_total DECIMAL(10, 2);
    DECLARE v_total_paid DECIMAL(10, 2);

    SET v_bill_total = (
        SELECT total_amount
        FROM Bills
        WHERE bill_id = NEW.bill_id
    );

    IF v_bill_total IS NOT NULL THEN
        SELECT COALESCE(SUM(amount_paid), 0.00)
        INTO v_total_paid
        FROM Payments
        WHERE bill_id = NEW.bill_id
          AND payment_id <> OLD.payment_id;

        IF (v_total_paid + NEW.amount_paid) > v_bill_total THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Overpayment rejected: cumulative payments cannot exceed bill total_amount.';
        END IF;
    END IF;
END//

DELIMITER ;
