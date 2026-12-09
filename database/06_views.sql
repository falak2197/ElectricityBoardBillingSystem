-- ============================================================================
-- File:        06_views.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Defines reusable SQL views for reporting, billing summaries,
--              and outstanding dues tracking.
-- Execution:   Run AFTER 05_sample_data.sql (Step 7 of 9).
-- Owner:       Shared (All Team Members)
-- ============================================================================

USE discom_billing_system;

-- ============================================================================
-- SECTION 1: Member 1 Views (Consumer & Area Summaries)
-- ============================================================================
-- TODO (Member 1): Create views such as vw_area_consumer_summary or
-- vw_active_consumers_by_area.


-- ============================================================================
-- SECTION 2: Member 2 Views (Meters, Tariffs & Consumption)
-- ============================================================================
-- TODO (Member 2): Create views such as vw_meter_consumption_history or
-- vw_consumer_tariff_details.


-- ============================================================================
-- SECTION 3: Member 3 Views (Monthly Billing & Charges)
-- ============================================================================
-- TODO (Member 3): Create views such as vw_monthly_bill_details or
-- vw_area_billing_summary.


-- ============================================================================
-- SECTION 4: Member 4 Views (Payments & Outstanding Dues)
-- ============================================================================
-- PROVISIONAL DEPENDENCY NOTE (Member 3 — Bills Table):
--   Member 3's `Bills` table in `03_bills.sql` is currently a placeholder.
--   `vw_outstanding_dues` and `vw_unpaid_bills` rely on the proposed `Bills`
--   columns (`bill_id`, `consumer_id`, `bill_date`, `due_date`, `total_amount`).
--   Verify exact column names with Member 3 before executing this script.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- View 4.1: vw_outstanding_dues
-- Purpose:  Calculates total paid, outstanding dues, and payment status for
--           every bill without storing redundant derived columns in `Bills`.
-- Formula:  outstanding_amount = total_amount - COALESCE(SUM(amount_paid), 0)
-- Note:     Negative balances are never masked as zero; instead, they are
--           explicitly flagged as 'Overpaid (Invalid)' for audit review.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_outstanding_dues AS
SELECT
    b.bill_id,
    b.consumer_id,
    b.total_amount,
    COALESCE(SUM(p.amount_paid), 0.00) AS total_paid,
    (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) AS outstanding_amount,
    CASE
        WHEN (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) < 0
            THEN 'Overpaid (Invalid)'
        WHEN (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) = 0
            THEN 'Fully Paid'
        WHEN COALESCE(SUM(p.amount_paid), 0.00) = 0
            THEN 'Unpaid'
        ELSE 'Partially Paid'
    END AS payment_status
FROM Bills b
LEFT JOIN Payments p
    ON b.bill_id = p.bill_id
GROUP BY
    b.bill_id,
    b.consumer_id,
    b.total_amount;

-- ----------------------------------------------------------------------------
-- View 4.2: vw_payment_details
-- Purpose:  Provides a clean transactional view of all recorded payments.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_payment_details AS
SELECT
    payment_id,
    bill_id,
    payment_date,
    amount_paid,
    payment_mode,
    transaction_ref
FROM Payments;

-- ----------------------------------------------------------------------------
-- View 4.3: vw_unpaid_bills
-- Purpose:  Lists all payable bills that have zero successful payments.
--           Consistent with `vw_outstanding_dues` ('Unpaid' status).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_unpaid_bills AS
SELECT
    b.bill_id,
    b.consumer_id,
    b.bill_date,
    b.due_date,
    b.total_amount,
    COALESCE(SUM(p.amount_paid), 0.00) AS total_paid,
    b.total_amount AS outstanding_amount,
    'Unpaid' AS payment_status
FROM Bills b
LEFT JOIN Payments p
    ON b.bill_id = p.bill_id
GROUP BY
    b.bill_id,
    b.consumer_id,
    b.bill_date,
    b.due_date,
    b.total_amount
HAVING
    COALESCE(SUM(p.amount_paid), 0.00) = 0
    AND b.total_amount > 0;
