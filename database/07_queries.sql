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
-- PROVISIONAL DEPENDENCY NOTE:
--   Queries referencing `Bills` assume Member 3's proposed columns:
--   `bill_id`, `consumer_id`, `bill_date`, `due_date`, and `total_amount`.
--   Consumer-wise queries group by `Bills.consumer_id` so they remain usable
--   independently of Member 1's `Consumers` column naming; comments indicate
--   where `Consumers` can be joined to display consumer names/numbers.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 4.A: INSERT a new payment record
-- Purpose:   Records a new payment against partially paid Bill #7, settling
--            its provisional remaining balance (1500.00 of 3000.00).
-- Note:      Query 4.T updates and Query 4.U safely deletes this test record
--            using its UNIQUE `transaction_ref` so baseline sample data stays
--            clean if the entire script is executed sequentially.
-- ----------------------------------------------------------------------------
INSERT INTO Payments (
    bill_id,
    payment_date,
    amount_paid,
    payment_mode,
    transaction_ref
) VALUES (
    7,
    '2026-04-02',
    1500.00,
    'UPI',
    'TXN-UPI-202604-0018'
);

-- ----------------------------------------------------------------------------
-- Query 4.B: SELECT payment history for a specific bill
-- Purpose:   Retrieves all payment installments recorded against Bill #6.
-- ----------------------------------------------------------------------------
SELECT
    payment_id,
    bill_id,
    payment_date,
    amount_paid,
    payment_mode,
    transaction_ref
FROM Payments
WHERE bill_id = 6
ORDER BY payment_date ASC, payment_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.C: SELECT payment history for a specific consumer
-- Purpose:   Lists every payment made across all bills belonging to Consumer #1.
-- Note:      Once Member 1 finalizes `Consumers`, you can also JOIN Consumers
--            on `b.consumer_id = c.consumer_id` to display `c.full_name`.
-- ----------------------------------------------------------------------------
SELECT
    b.consumer_id,
    b.bill_id,
    b.bill_date,
    b.total_amount AS bill_total,
    p.payment_id,
    p.payment_date,
    p.amount_paid,
    p.payment_mode,
    p.transaction_ref
FROM Payments p
INNER JOIN Bills b
    ON p.bill_id = b.bill_id
WHERE b.consumer_id = 1
ORDER BY p.payment_date DESC, p.payment_id DESC;

-- ----------------------------------------------------------------------------
-- Query 4.D: Calculate total revenue collected using SUM()
-- Purpose:   Computes total successful payment collections across the DISCOM.
-- ----------------------------------------------------------------------------
SELECT
    COALESCE(SUM(amount_paid), 0.00) AS total_revenue_collected
FROM Payments;

-- ----------------------------------------------------------------------------
-- Query 4.E: Calculate outstanding dues for every bill
-- Purpose:   Computes total paid, outstanding amount, and payment status per
--            bill using COALESCE() so unpaid bills show 0.00 paid.
--            Negative dues are flagged as 'Overpaid (Invalid)' rather than
--            silently masked as zero.
-- ----------------------------------------------------------------------------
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
    b.total_amount
ORDER BY b.bill_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.F: Find completely unpaid bills
-- Purpose:   Lists payable bills that have zero successful payments.
--            (Also available via the reusable view `vw_unpaid_bills`.)
-- ----------------------------------------------------------------------------
SELECT
    b.bill_id,
    b.consumer_id,
    b.bill_date,
    b.due_date,
    b.total_amount AS outstanding_amount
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
    AND b.total_amount > 0
ORDER BY b.due_date ASC, b.bill_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.G: Find partially paid bills
-- Purpose:   Lists bills where at least one payment was made, but a positive
--            outstanding balance still remains.
-- ----------------------------------------------------------------------------
SELECT
    b.bill_id,
    b.consumer_id,
    b.total_amount,
    COALESCE(SUM(p.amount_paid), 0.00) AS total_paid,
    (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) AS outstanding_amount
FROM Bills b
LEFT JOIN Payments p
    ON b.bill_id = p.bill_id
GROUP BY
    b.bill_id,
    b.consumer_id,
    b.total_amount
HAVING
    COALESCE(SUM(p.amount_paid), 0.00) > 0
    AND (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) > 0
ORDER BY outstanding_amount DESC;

-- ----------------------------------------------------------------------------
-- Query 4.H: Find fully paid bills
-- Purpose:   Lists bills whose total successful payments equal total_amount.
-- ----------------------------------------------------------------------------
SELECT
    b.bill_id,
    b.consumer_id,
    b.total_amount,
    COALESCE(SUM(p.amount_paid), 0.00) AS total_paid,
    (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) AS outstanding_amount
FROM Bills b
LEFT JOIN Payments p
    ON b.bill_id = p.bill_id
GROUP BY
    b.bill_id,
    b.consumer_id,
    b.total_amount
HAVING
    (b.total_amount - COALESCE(SUM(p.amount_paid), 0.00)) = 0
ORDER BY b.bill_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.I: Calculate total outstanding dues for the DISCOM
-- Purpose:   Aggregates payments per bill in a derived table first so that
--            bills with multiple payments do not inflate `total_billed_amount`.
-- ----------------------------------------------------------------------------
SELECT
    COALESCE(SUM(b.total_amount), 0.00) AS total_billed_amount,
    COALESCE(SUM(COALESCE(p_agg.total_paid, 0.00)), 0.00) AS total_collected_amount,
    COALESCE(SUM(b.total_amount - COALESCE(p_agg.total_paid, 0.00)), 0.00) AS total_outstanding_dues
FROM Bills b
LEFT JOIN (
    SELECT
        bill_id,
        SUM(amount_paid) AS total_paid
    FROM Payments
    GROUP BY bill_id
) p_agg
    ON b.bill_id = p_agg.bill_id;

-- ----------------------------------------------------------------------------
-- Query 4.J: Monthly revenue report using GROUP BY
-- Purpose:   Summarizes transaction count and collected revenue by year/month.
-- ----------------------------------------------------------------------------
SELECT
    YEAR(payment_date) AS payment_year,
    MONTH(payment_date) AS payment_month,
    DATE_FORMAT(payment_date, '%Y-%m') AS collection_month,
    COUNT(payment_id) AS payment_count,
    SUM(amount_paid) AS monthly_revenue
FROM Payments
GROUP BY
    YEAR(payment_date),
    MONTH(payment_date),
    DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY
    payment_year ASC,
    payment_month ASC;

-- ----------------------------------------------------------------------------
-- Query 4.K: Consumer-wise payment summary
-- Purpose:   Summarizes total bills, total billed, total paid, and total
--            outstanding dues per consumer without multi-payment fan-out.
-- ----------------------------------------------------------------------------
SELECT
    b.consumer_id,
    COUNT(b.bill_id) AS total_bills,
    SUM(b.total_amount) AS total_billed,
    SUM(COALESCE(p_agg.total_paid, 0.00)) AS total_paid,
    SUM(b.total_amount - COALESCE(p_agg.total_paid, 0.00)) AS total_outstanding_dues
FROM Bills b
LEFT JOIN (
    SELECT
        bill_id,
        SUM(amount_paid) AS total_paid
    FROM Payments
    GROUP BY bill_id
) p_agg
    ON b.bill_id = p_agg.bill_id
GROUP BY b.consumer_id
ORDER BY total_outstanding_dues DESC, b.consumer_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.L: Find consumers with the highest outstanding dues
-- Purpose:   Ranks consumers who still owe money from highest dues to lowest.
--            (Adjust LIMIT as needed for top-N recovery lists.)
-- ----------------------------------------------------------------------------
SELECT
    b.consumer_id,
    SUM(b.total_amount) AS total_billed,
    SUM(COALESCE(p_agg.total_paid, 0.00)) AS total_paid,
    SUM(b.total_amount - COALESCE(p_agg.total_paid, 0.00)) AS total_outstanding_dues
FROM Bills b
LEFT JOIN (
    SELECT
        bill_id,
        SUM(amount_paid) AS total_paid
    FROM Payments
    GROUP BY bill_id
) p_agg
    ON b.bill_id = p_agg.bill_id
GROUP BY b.consumer_id
HAVING total_outstanding_dues > 0
ORDER BY total_outstanding_dues DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Query 4.M: Find highest payment using MAX()
-- Purpose:   Retrieves the maximum single payment amount and the matching
--            payment transaction record(s).
-- ----------------------------------------------------------------------------
SELECT
    MAX(amount_paid) AS highest_payment_amount
FROM Payments;

SELECT
    payment_id,
    bill_id,
    payment_date,
    amount_paid,
    payment_mode,
    transaction_ref
FROM Payments
WHERE amount_paid = (
    SELECT MAX(amount_paid)
    FROM Payments
);

-- ----------------------------------------------------------------------------
-- Query 4.N: Find average payment using AVG()
-- Purpose:   Calculates the average transaction amount across all payments.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(AVG(amount_paid), 2) AS average_payment_amount
FROM Payments;

-- ----------------------------------------------------------------------------
-- Query 4.O: Count total payments using COUNT()
-- Purpose:   Counts total payment transactions and distinct paid/partial bills.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_payment_transactions,
    COUNT(DISTINCT bill_id) AS distinct_bills_with_payments
FROM Payments;

-- ----------------------------------------------------------------------------
-- Query 4.P: GROUP BY and HAVING query
-- Purpose:   Summarizes revenue by payment mode and filters only modes whose
--            total collected revenue is at least 3000.00.
-- ----------------------------------------------------------------------------
SELECT
    payment_mode,
    COUNT(payment_id) AS transaction_count,
    SUM(amount_paid) AS total_collected,
    ROUND(AVG(amount_paid), 2) AS avg_transaction_amount
FROM Payments
GROUP BY payment_mode
HAVING SUM(amount_paid) >= 3000.00
ORDER BY total_collected DESC;

-- ----------------------------------------------------------------------------
-- Query 4.Q: INNER JOIN Bills and Payments
-- Purpose:   Displays every recorded payment alongside its corresponding bill.
--            (Bills without payments are excluded by INNER JOIN.)
-- ----------------------------------------------------------------------------
SELECT
    b.bill_id,
    b.consumer_id,
    b.bill_date,
    b.total_amount AS bill_total,
    p.payment_id,
    p.payment_date,
    p.amount_paid,
    p.payment_mode,
    p.transaction_ref
FROM Bills b
INNER JOIN Payments p
    ON b.bill_id = p.bill_id
ORDER BY b.bill_id ASC, p.payment_date ASC;

-- ----------------------------------------------------------------------------
-- Query 4.R: LEFT JOIN query to include unpaid bills
-- Purpose:   Lists all bills and any matching payments; unpaid bills still
--            appear with NULL payment fields and 0.00 displayed via COALESCE().
-- ----------------------------------------------------------------------------
SELECT
    b.bill_id,
    b.consumer_id,
    b.bill_date,
    b.due_date,
    b.total_amount AS bill_total,
    p.payment_id,
    p.payment_date,
    COALESCE(p.amount_paid, 0.00) AS amount_paid,
    COALESCE(p.payment_mode, 'No Payment') AS payment_mode,
    p.transaction_ref
FROM Bills b
LEFT JOIN Payments p
    ON b.bill_id = p.bill_id
ORDER BY b.bill_id ASC, p.payment_date ASC;

-- ----------------------------------------------------------------------------
-- Query 4.S: Nested query / subquery for consumers with outstanding dues
-- Purpose:   Uses a correlated subquery to find all consumers who have at
--            least one bill where total payments are less than total_amount.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    b.consumer_id
FROM Bills b
WHERE b.total_amount > (
    SELECT COALESCE(SUM(p.amount_paid), 0.00)
    FROM Payments p
    WHERE p.bill_id = b.bill_id
)
ORDER BY b.consumer_id ASC;

-- ----------------------------------------------------------------------------
-- Query 4.T: UPDATE query (safe single-record mode correction)
-- Purpose:   Demonstrates correcting a mistakenly recorded `payment_mode` on
--            the test payment inserted in Query 4.A using its UNIQUE key.
-- Note:      In production financial systems, `amount_paid` and `bill_id`
--            should not be silently altered; use controlled reversal/receipt
--            corrections instead. Using UNIQUE `transaction_ref` also obeys
--            MySQL Workbench's Safe Updates mode (`SQL_SAFE_UPDATES = 1`).
-- ----------------------------------------------------------------------------
UPDATE Payments
SET payment_mode = 'Net Banking'
WHERE transaction_ref = 'TXN-UPI-202604-0018';

-- ----------------------------------------------------------------------------
-- Query 4.U: DELETE query with safe condition and comments
-- Purpose:   Safely removes ONLY the temporary test payment inserted in
--            Query 4.A, targeted by its UNIQUE `transaction_ref`.
-- Warning:   Never run DELETE FROM Payments without a primary-key or unique
--            WHERE filter, as removing settled payments corrupts audit trails.
--            Note also that `fk_payments_bill` uses ON DELETE RESTRICT so
--            parent `Bills` rows cannot be deleted while payments exist.
-- ----------------------------------------------------------------------------
DELETE FROM Payments
WHERE transaction_ref = 'TXN-UPI-202604-0018';

-- ----------------------------------------------------------------------------
-- Query 4.V: Verification queries for outstanding dues accuracy
-- Purpose:   1. Confirms DISCOM totals from `vw_outstanding_dues` match raw
--               `Bills` and `Payments` aggregations.
--            2. Detects any invalid negative outstanding dues (expected: 0 rows).
--            3. Confirms status bucket counts sum to total number of bills.
-- ----------------------------------------------------------------------------
-- V.1: View vs raw table total reconciliation
SELECT
    (SELECT COALESCE(SUM(total_amount), 0.00) FROM Bills) AS raw_total_billed,
    (SELECT COALESCE(SUM(amount_paid), 0.00) FROM Payments) AS raw_total_paid,
    (SELECT COALESCE(SUM(total_amount), 0.00) FROM vw_outstanding_dues) AS view_total_billed,
    (SELECT COALESCE(SUM(total_paid), 0.00) FROM vw_outstanding_dues) AS view_total_paid,
    (SELECT COALESCE(SUM(outstanding_amount), 0.00) FROM vw_outstanding_dues) AS view_total_outstanding;

-- V.2: Negative outstanding dues / overpayment check (must return 0 rows)
SELECT
    bill_id,
    consumer_id,
    total_amount,
    total_paid,
    outstanding_amount,
    payment_status
FROM vw_outstanding_dues
WHERE outstanding_amount < 0
   OR payment_status = 'Overpaid (Invalid)';

-- V.3: Bill count breakdown by derived payment_status
SELECT
    payment_status,
    COUNT(*) AS bill_count,
    SUM(outstanding_amount) AS status_outstanding_total
FROM vw_outstanding_dues
GROUP BY payment_status
ORDER BY payment_status ASC;
