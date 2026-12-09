-- ============================================================================
-- File:        05_sample_data.sql
-- Project:     Electricity Board (DISCOM) Billing System
-- Purpose:     Populates realistic sample data in parent-to-child order.
-- Execution:   Run AFTER 04_payments.sql (Step 6 of 9).
-- Owner:       Shared (Each member populates their assigned tables)
-- ============================================================================

USE discom_billing_system;

-- ============================================================================
-- SECTION 1: Member 1 — Areas & Consumers
-- ============================================================================
-- TODO (Member 1): Insert sample records into Areas.

-- TODO (Member 1): Insert sample records into Consumers.


-- ============================================================================
-- SECTION 2: Member 2 — Tariff_Plans, Meters & Meter_Readings
-- ============================================================================
-- TODO (Member 2): Insert sample records into Tariff_Plans.

-- TODO (Member 2): Insert sample records into Meters.

-- TODO (Member 2): Insert sample records into Meter_Readings.


-- ============================================================================
-- SECTION 3: Member 3 — Bills
-- ============================================================================
-- TODO (Member 3): Insert sample records into Bills corresponding to Meter_Readings.


-- ============================================================================
-- SECTION 4: Member 4 — Payments
-- ============================================================================
-- INTEGRATION DEPENDENCY (Member 3 — Bills Sample Data):
--   Section 3 (Member 3's Bills inserts) is currently a placeholder.
--   Do NOT run Section 4 until Member 1, Member 2, and Member 3 have inserted
--   parent records (Areas, Consumers, Tariff_Plans, Meters, Meter_Readings,
--   and Bills), because `fk_payments_bill` enforces valid `bill_id` references
--   and the overpayment trigger checks `Bills.total_amount`.
--
-- Provisional Bills Assumptions Used Below (15+ Bills expected: bill_id 1..15):
--   - bill_id = 1  (total_amount = 1250.00) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 2  (total_amount = 2400.00) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 3  (total_amount =  890.50) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 4  (total_amount = 4150.00) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 5  (total_amount = 3600.00) -> Scenario 3 & 1: Multiple payments, Fully Paid
--   - bill_id = 6  (total_amount = 5200.00) -> Scenario 3 & 1: 3 payments, Fully Paid
--   - bill_id = 7  (total_amount = 3000.00) -> Scenario 2: Partially Paid (1500.00 paid, 1500.00 due)
--   - bill_id = 8  (total_amount = 2750.00) -> Scenario 2: Partially Paid (1000.00 paid, 1750.00 due)
--   - bill_id = 9  (total_amount = 6000.00) -> Scenario 2 & 3: Multiple payments, Partially Paid (4000.00 paid, 2000.00 due)
--   - bill_id = 10 (total_amount = 1820.00) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 11 (total_amount = 4500.00) -> Scenario 2 & 3: Multiple payments, Partially Paid (3500.00 paid, 1000.00 due)
--   - bill_id = 12 (total_amount =  950.00) -> Scenario 1: Fully Paid (1 payment)
--   - bill_id = 13, 14, 15+                 -> Scenario 4: Bills with NO payments (Unpaid)
--   Confirm and align `bill_id` and `amount_paid` values once Member 3 finalizes Section 3.
-- ============================================================================

INSERT INTO Payments (
    bill_id,
    payment_date,
    amount_paid,
    payment_mode,
    transaction_ref
) VALUES
    -- Scenario 1: Fully paid bills (single payment)
    (1,  '2026-01-12', 1250.00, 'UPI',         'TXN-UPI-202601-0001'),
    (2,  '2026-01-14', 2400.00, 'Net Banking', 'TXN-NBK-202601-0002'),
    (3,  '2026-01-15',  890.50, 'Cash',        'TXN-CSH-202601-0003'),
    (4,  '2026-01-18', 4150.00, 'Card',        'TXN-CRD-202601-0004'),

    -- Scenario 3 + 1: Multiple payments against a single bill -> Fully Paid
    (5,  '2026-02-05', 2000.00, 'UPI',         'TXN-UPI-202602-0005'),
    (5,  '2026-02-12', 1600.00, 'Net Banking', 'TXN-NBK-202602-0006'),

    (6,  '2026-02-06', 2000.00, 'Cash',        'TXN-CSH-202602-0007'),
    (6,  '2026-02-10', 1500.00, 'UPI',         'TXN-UPI-202602-0008'),
    (6,  '2026-02-18', 1700.00, 'Card',        'TXN-CRD-202602-0009'),

    -- Scenario 2: Partially paid bills (single installment)
    (7,  '2026-02-19', 1500.00, 'UPI',         'TXN-UPI-202602-0010'),
    (8,  '2026-02-22', 1000.00, 'Cash',        'TXN-CSH-202602-0011'),

    -- Scenario 2 + 3: Multiple payments against a single bill -> Partially Paid
    (9,  '2026-03-04', 2500.00, 'Card',        'TXN-CRD-202603-0012'),
    (9,  '2026-03-11', 1500.00, 'UPI',         'TXN-UPI-202603-0013'),

    -- Additional fully paid and partially paid records across March 2026
    (10, '2026-03-14', 1820.00, 'UPI',         'TXN-UPI-202603-0014'),
    (11, '2026-03-16', 2500.00, 'Net Banking', 'TXN-NBK-202603-0015'),
    (11, '2026-03-21', 1000.00, 'Cash',        'TXN-CSH-202603-0016'),
    (12, '2026-03-25',  950.00, 'Card',        'TXN-CRD-202603-0017');

-- Note for Scenario 4 (Bills with no payments):
--   Bills 13, 14, and 15+ intentionally have NO rows inserted in `Payments`
--   so that unpaid-bill views (`vw_unpaid_bills`), LEFT JOIN queries, and
--   COALESCE() outstanding dues calculations can be verified.
