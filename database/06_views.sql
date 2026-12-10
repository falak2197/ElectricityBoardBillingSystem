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
-- Purpose: Combines registered consumer account details with their assigned
--          distribution area information into a single reusable virtual table.
--          Simplifies downstream reporting and filtering by city, pincode,
--          or consumer_type without repeating multi-table JOIN logic.
CREATE OR REPLACE VIEW consumer_details_view AS
SELECT
    c.consumer_id     AS consumer_id,
    c.consumer_name   AS consumer_name,
    c.phone_number    AS phone_number,
    c.email           AS email,
    c.address         AS address,
    c.connection_date AS connection_date,
    c.consumer_type   AS consumer_type,
    c.area_id         AS area_id,
    a.area_name       AS area_name,
    a.city            AS city,
    a.pincode         AS pincode
FROM Consumers AS c
INNER JOIN Areas AS a
    ON c.area_id = a.area_id;

-- Usage & Verification Queries for consumer_details_view
-- 1. Display all records from the view
SELECT *
FROM consumer_details_view
ORDER BY consumer_id ASC;

-- 2. Filter consumers by city using the view
SELECT
    consumer_id,
    consumer_name,
    phone_number,
    consumer_type,
    area_name,
    city,
    pincode
FROM consumer_details_view
WHERE city = 'Bengaluru'
ORDER BY consumer_name ASC;

-- 3. Filter consumers by consumer_type using the view
SELECT
    consumer_id,
    consumer_name,
    phone_number,
    email,
    connection_date,
    consumer_type,
    area_name,
    city
FROM consumer_details_view
WHERE consumer_type = 'Commercial'
ORDER BY city ASC, consumer_name ASC;


-- ============================================================================
-- SECTION 2: Member 2 Views (Meters, Tariffs & Consumption)
-- ============================================================================
-- One row per meter and reading month, including historical readings from
-- meters that are currently inactive.
CREATE OR REPLACE VIEW vw_monthly_meter_consumption AS
SELECT
    r.reading_id,
    m.meter_id,
    m.meter_number,
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    DATE_SUB(r.reading_date, INTERVAL (DAYOFMONTH(r.reading_date) - 1) DAY) AS reading_month,
    r.reading_date,
    r.previous_reading,
    r.current_reading,
    r.units_consumed
FROM Meter_Readings AS r
INNER JOIN Meters AS m ON m.meter_id = r.meter_id
INNER JOIN Consumers AS c ON c.consumer_id = m.consumer_id;


-- ============================================================================
-- SECTION 3: Member 3 Views (Monthly Billing & Charges)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- View 3.1: vw_monthly_bill_details
-- Purpose:  Combines Bills, Meter_Readings, Meters, Consumers, and Tariff_Plans
--           into a single consolidated invoice view showing meter reading
--           consumption, tariff rates, itemized charges, and bill lifecycle
--           status (Draft / Issued / Cancelled).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_bill_details AS
SELECT
    b.bill_id,
    b.bill_number,
    b.consumer_id,
    c.consumer_name,
    c.consumer_type,
    m.meter_number,
    r.reading_id,
    r.reading_date,
    r.units_consumed,
    b.units_billed,
    t.tariff_id,
    t.tariff_name,
    t.rate_per_unit,
    b.energy_charges,
    b.fixed_charges,
    b.tax_amount,
    b.total_amount,
    b.bill_date,
    b.due_date,
    b.bill_status
FROM Bills AS b
INNER JOIN Meter_Readings AS r
    ON b.reading_id = r.reading_id
INNER JOIN Meters AS m
    ON r.meter_id = m.meter_id
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
INNER JOIN Tariff_Plans AS t
    ON b.tariff_id = t.tariff_id;

-- ----------------------------------------------------------------------------
-- View 3.2: vw_area_billing_summary
-- Purpose:  Summarizes consumer counts, generated bill counts, total units
--           billed, itemized charges, and total billed amount per distribution
--           area (including areas with zero bills via LEFT JOIN).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_area_billing_summary AS
SELECT
    a.area_id,
    a.area_name,
    a.city,
    a.pincode,
    COUNT(DISTINCT c.consumer_id)               AS registered_consumers,
    COUNT(b.bill_id)                            AS total_bills,
    COALESCE(SUM(b.units_billed), 0.00)         AS total_units_billed,
    COALESCE(SUM(b.energy_charges), 0.00)       AS total_energy_charges,
    COALESCE(SUM(b.fixed_charges), 0.00)        AS total_fixed_charges,
    COALESCE(SUM(b.tax_amount), 0.00)           AS total_tax_amount,
    COALESCE(SUM(b.total_amount), 0.00)         AS total_billed_amount,
    ROUND(COALESCE(AVG(b.total_amount), 0.00), 2) AS average_bill_amount
FROM Areas AS a
LEFT JOIN Consumers AS c
    ON a.area_id = c.area_id
LEFT JOIN Bills AS b
    ON c.consumer_id = b.consumer_id
GROUP BY
    a.area_id,
    a.area_name,
    a.city,
    a.pincode;

-- Usage & Verification Queries for Member 3 Views
-- 1. Display all monthly bill details ordered by bill_date and bill_id
SELECT
    bill_id,
    bill_number,
    consumer_name,
    consumer_type,
    meter_number,
    reading_date,
    units_consumed,
    tariff_name,
    rate_per_unit,
    energy_charges,
    fixed_charges,
    tax_amount,
    total_amount,
    bill_date,
    due_date,
    bill_status
FROM vw_monthly_bill_details
ORDER BY bill_date ASC, bill_id ASC;

-- 2. Filter monthly bill details for December 2025 readings (billed Jan 2026)
SELECT
    bill_id,
    bill_number,
    consumer_name,
    meter_number,
    units_consumed,
    total_amount,
    bill_status
FROM vw_monthly_bill_details
WHERE reading_date BETWEEN '2025-12-01' AND '2025-12-31'
ORDER BY total_amount DESC;

-- 3. Display area-wise billing summary ordered by total_billed_amount DESC
SELECT
    area_id,
    area_name,
    city,
    registered_consumers,
    total_bills,
    total_units_billed,
    total_billed_amount,
    average_bill_amount
FROM vw_area_billing_summary
ORDER BY total_billed_amount DESC, area_id ASC;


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
