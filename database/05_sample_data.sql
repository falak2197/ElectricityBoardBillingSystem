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
-- Member 1: Insert 10 distribution areas across 5 cities
INSERT INTO Areas (area_id, area_name, city, pincode) VALUES
    (1,  'Andheri West',             'Mumbai',    '400053'),
    (2,  'Bandra East',              'Mumbai',    '400051'),
    (3,  'Kothrud',                  'Pune',      '411038'),
    (4,  'Hinjewadi Phase 1',        'Pune',      '411057'),
    (5,  'Indiranagar',              'Bengaluru', '560038'),
    (6,  'Whitefield',               'Bengaluru', '560066'),
    (7,  'Navrangpura',              'Ahmedabad', '380009'),
    (8,  'Naroda Industrial Estate', 'Ahmedabad', '382330'),
    (9,  'Malviya Nagar',            'Jaipur',    '302017'),
    (10, 'Sitapura Industrial Area', 'Jaipur',    '302022');

-- Member 1: Insert 24 electricity consumers (12 Domestic, 7 Commercial, 5 Industrial)
INSERT INTO Consumers (
    consumer_id, consumer_name, address, phone_number, email,
    connection_date, consumer_type, area_id
) VALUES
    (1,  'Aarav Kulkarni',                   'Flat 402, Sea Breeze Apartments, Lokhandwala, Andheri West',  '+91-9820110001', 'aarav.kulkarni@example.in',      '2020-03-15', 'Domestic',   1),
    (2,  'Meera Deshmukh',                   '14B, Link Road Plaza, Andheri West',                            '+91-9820110002', 'meera.deshmukh@example.in',      '2021-07-22', 'Commercial', 1),
    (3,  'Horizon Retail Mart Pvt Ltd',      'Shop 12-15, Versova Hub, Andheri West',                         '+91-9820110003', 'billing@horizonmart.in',         '2022-01-10', 'Commercial', 1),
    (4,  'Rohan Chatterjee',                 'Flat 701, Kalina Heights, Bandra East',                         '+91-9820110004', 'rohan.chatterjee@example.in',    '2019-11-05', 'Domestic',   2),
    (5,  'Bandra Diagnostics Centre',        'Ground Floor, BKC Enclave, Bandra East',                        '+91-9820110005', 'accounts@bandradiagnostics.in',  '2023-04-18', 'Commercial', 2),
    (6,  'Sneha Joshi',                      'Row House 8, Paud Road, Kothrud',                               '+91-9822020006', 'sneha.joshi@example.in',         '2020-08-12', 'Domestic',   3),
    (7,  'Vikram Gokhale',                   'Flat 203, Sahyadri Residency, Kothrud',                         '+91-9822020007', 'vikram.gokhale@example.in',      '2021-02-28', 'Domestic',   3),
    (8,  'Deccan Precision Tools',           'Plot 19, Karve Industrial Lane, Kothrud',                       '+91-9822020008', 'plant@deccanprecision.in',       '2019-06-14', 'Industrial', 3),
    (9,  'Ananya Nair',                      'Tower C-904, Blue Ridge Township, Hinjewadi Phase 1',           '+91-9822020009', 'ananya.nair@example.in',         '2023-09-01', 'Domestic',   4),
    (10, 'Infotech Park Cafeteria Services', 'Building 3, IT Hub Road, Hinjewadi Phase 1',                    '+91-9822020010', 'ops@infotechcafe.in',            '2022-05-19', 'Commercial', 4),
    (11, 'Karthik Subramanian',              'No. 44, 100 Feet Road, Indiranagar',                            '+91-9845030011', 'karthik.subramanian@example.in', '2020-12-03', 'Domestic',   5),
    (12, 'Cauvery Book House',               '12th Main, HAL 2nd Stage, Indiranagar',                         '+91-9845030012', 'finance@cauverybooks.in',        '2021-10-11', 'Commercial', 5),
    (13, 'Priya Menon',                      'Villa 16, Palm Meadows, Whitefield',                            '+91-9845030013', 'priya.menon@example.in',         '2022-07-07', 'Domestic',   6),
    (14, 'Nikhil Gowda',                     'Apartment 505, Prestige Shantiniketan, Whitefield',             '+91-9845030014', 'nikhil.gowda@example.in',        '2024-01-25', 'Domestic',   6),
    (15, 'Southern Fabrication Works',       'Plot 42, EPIP Zone, Whitefield',                                '+91-9845030015', 'power@southernfab.in',           '2020-02-17', 'Industrial', 6),
    (16, 'Devansh Patel',                    'Bungalow 9, CG Road Cross Lane, Navrangpura',                   '+91-9825040016', 'devansh.patel@example.in',       '2019-09-30', 'Domestic',   7),
    (17, 'Sabarmati Heritage Hotel',         'Plot 7, Ashram Road, Navrangpura',                              '+91-9825040017', 'utilities@sabarmatihotel.in',    '2021-06-08', 'Commercial', 7),
    (18, 'Kiran Shah',                       'Flat 302, Shivalik Residency, Navrangpura',                     '+91-9825040018', 'kiran.shah@example.in',          '2024-03-14', 'Domestic',   7),
    (19, 'Gujarat Polymer Industries',       'Shed 104, GIDC Phase II, Naroda Industrial Estate',             '+91-9825040019', 'admin@gujaratpolymers.in',       '2019-04-21', 'Industrial', 8),
    (20, 'Western Textile Mills Pvt Ltd',    'Plot 218, GIDC Phase III, Naroda Industrial Estate',            '+91-9825040020', 'energy@westerntextiles.in',      '2020-10-05', 'Industrial', 8),
    (21, 'Aditi Rathore',                    'House 58, Sector 4, Malviya Nagar',                             '+91-9829050021', 'aditi.rathore@example.in',       '2022-11-19', 'Domestic',   9),
    (22, 'Manish Agarwal',                   'Plot 112, JLN Marg Lane, Malviya Nagar',                        '+91-9829050022', 'manish.agarwal@example.in',      '2023-08-27', 'Domestic',   9),
    (23, 'Pink City Superstore',             'SCO 14, Gaurav Tower Road, Malviya Nagar',                      '+91-9829050023', 'accounts@pinkcitystore.in',      '2024-05-09', 'Commercial', 9),
    (24, 'Rajputana Marble & Granite Unit',  'Plot G-76, RIICO Phase II, Sitapura Industrial Area',           '+91-9829050024', 'plant@rajputanamarble.in',       '2021-04-02', 'Industrial', 10);


-- ============================================================================
-- SECTION 2: Member 2 — Tariff_Plans, Meters & Meter_Readings
-- ============================================================================
-- Member 2: Tariff periods demonstrate a Domestic rate change in December.
INSERT INTO Tariff_Plans (
    tariff_id, tariff_name, consumer_type, rate_per_unit, fixed_charge, effective_from, effective_to
) VALUES
    (1, 'Domestic Standard',    'Domestic',   5.50,  90.00, '2025-01-01', '2025-11-30'),
    (2, 'Domestic Revised',     'Domestic',   6.00, 100.00, '2025-12-01', '2026-12-31'),
    (3, 'Commercial Standard',  'Commercial', 8.00, 200.00, '2025-01-01', NULL),
    (4, 'Industrial Standard',  'Industrial', 9.50, 500.00, '2025-01-01', NULL),
    (5, 'Domestic 2027',        'Domestic',   7.00, 110.00, '2027-01-01', NULL);

-- Member 2: Consumer 1 has two active meters. Meter 8 has historical usage.
INSERT INTO Meters (
    meter_id, meter_number, consumer_id, installation_date, meter_type, meter_status
) VALUES
    (1, 'DS-MTR-001',  1, '2020-03-15', 'Digital', 'Active'),
    (2, 'DS-MTR-002',  2, '2021-07-22', 'Smart',   'Active'),
    (3, 'DS-MTR-003',  4, '2019-11-05', 'Digital', 'Active'),
    (4, 'DS-MTR-004',  8, '2019-06-14', 'Smart',   'Active'),
    (5, 'DS-MTR-005', 12, '2021-10-11', 'Digital', 'Active'),
    (6, 'DS-MTR-006', 15, '2020-02-17', 'Smart',   'Active'),
    (7, 'DS-MTR-007',  1, '2023-06-01', 'Smart',   'Active'),
    (8, 'DS-MTR-008', 18, '2024-03-14', 'Digital', 'Inactive');

-- Member 2: Each meter's next reading starts at its last recorded value.
-- MySQL computes units_consumed from the two readings.
INSERT INTO Meter_Readings (
    reading_id, meter_id, reading_date, previous_reading, current_reading
) VALUES
    ( 1, 1, '2025-11-30',  1230.00,  1450.00),
    ( 2, 2, '2025-11-30',  5680.00,  6280.00),
    ( 3, 3, '2025-11-30',   860.00,  1030.00),
    ( 4, 4, '2025-11-30', 38600.00, 40950.00),
    ( 5, 5, '2025-11-30',  8000.00,  8360.00),
    ( 6, 6, '2025-11-30', 27150.00, 28850.00),
    ( 7, 7, '2025-11-30',   240.00,   320.00),
    ( 8, 8, '2025-11-30',   640.00,   750.00),
    ( 9, 1, '2025-12-31',  1450.00,  1700.00),
    (10, 2, '2025-12-31',  6280.00,  6930.00),
    (11, 3, '2025-12-31',  1030.00,  1225.50),
    (12, 4, '2025-12-31', 40950.00, 43550.00),
    (13, 5, '2025-12-31',  8360.00,  8750.00),
    (14, 6, '2025-12-31', 28850.00, 30690.00),
    (15, 7, '2025-12-31',   320.00,   410.00);


-- ============================================================================
-- SECTION 3: Member 3 — Bills
-- ============================================================================
-- Member 3: Insert 15 monthly electricity bills corresponding 1:1 to
--           Meter_Readings (reading_id 1..15) across Nov 2025 and Dec 2025.
-- Calculation Policy:
--   - units_billed   = Meter_Readings.units_consumed (current - previous)
--   - energy_charges = units_billed * Tariff_Plans.rate_per_unit
--   - fixed_charges  = Tariff_Plans.fixed_charge
--   - tax_amount     = ROUND(energy_charges * 0.05, 2)  (5% Electricity Duty)
--   - total_amount   = energy_charges + fixed_charges + tax_amount (STORED)
-- Tariff Selection:
--   - Nov 2025 Domestic (reading_date 2025-11-30) -> Tariff 1 (5.50/kWh, 90.00 fixed)
--   - Dec 2025 Domestic (reading_date 2025-12-31) -> Tariff 2 (6.00/kWh, 100.00 fixed)
--   - Commercial (all 2025 dates)                 -> Tariff 3 (8.00/kWh, 200.00 fixed)
--   - Industrial (all 2025 dates)                 -> Tariff 4 (9.50/kWh, 500.00 fixed)
-- Integration Compatibility Note (Member 4 — Payments):
--   Member 4's Section 4 below was written provisionally before Member 2's
--   readings/tariffs were committed. To ensure all 15 bills satisfy Member 4's
--   overpayment trigger (total_amount >= cumulative payments in Section 4 and
--   Query 4.A) and keep bill_id 13..15 unpaid, bill_id 1..15 are ordered so
--   each bill's calculated total_amount covers Member 4's payments on that ID.
INSERT INTO Bills (
    bill_id,
    bill_number,
    consumer_id,
    reading_id,
    tariff_id,
    bill_date,
    due_date,
    units_billed,
    energy_charges,
    fixed_charges,
    tax_amount,
    bill_status
) VALUES
    -- Nov 2025 & Dec 2025 Bills (bill_id 1..12 have payments in Section 4)
    ( 1, 'BILL-202512-0001',  1,  9, 2, '2026-01-01', '2026-01-16',  250.00,  1500.00, 100.00,   75.00, 'Issued'),
    ( 2, 'BILL-202511-0002',  2,  2, 3, '2025-12-01', '2025-12-16',  600.00,  4800.00, 200.00,  240.00, 'Issued'),
    ( 3, 'BILL-202511-0003',  4,  3, 1, '2025-12-01', '2025-12-16',  170.00,   935.00,  90.00,   46.75, 'Issued'),
    ( 4, 'BILL-202511-0004',  8,  4, 4, '2025-12-01', '2025-12-16', 2350.00, 22325.00, 500.00, 1116.25, 'Issued'),
    ( 5, 'BILL-202511-0005', 15,  6, 4, '2025-12-01', '2025-12-16', 1700.00, 16150.00, 500.00,  807.50, 'Issued'),
    ( 6, 'BILL-202512-0006',  8, 12, 4, '2026-01-01', '2026-01-16', 2600.00, 24700.00, 500.00, 1235.00, 'Issued'),
    ( 7, 'BILL-202511-0007', 12,  5, 3, '2025-12-01', '2025-12-16',  360.00,  2880.00, 200.00,  144.00, 'Issued'),
    ( 8, 'BILL-202511-0008',  1,  1, 1, '2025-12-01', '2025-12-16',  220.00,  1210.00,  90.00,   60.50, 'Issued'),
    ( 9, 'BILL-202512-0009', 15, 14, 4, '2026-01-01', '2026-01-16', 1840.00, 17480.00, 500.00,  874.00, 'Issued'),
    (10, 'BILL-202512-0010', 12, 13, 3, '2026-01-01', '2026-01-16',  390.00,  3120.00, 200.00,  156.00, 'Issued'),
    (11, 'BILL-202512-0011',  2, 10, 3, '2026-01-01', '2026-01-16',  650.00,  5200.00, 200.00,  260.00, 'Issued'),
    (12, 'BILL-202512-0012',  4, 11, 2, '2026-01-01', '2026-01-16',  195.50,  1173.00, 100.00,   58.65, 'Issued'),
    -- Unpaid Bills (bill_id 13..15 have zero payments in Section 4)
    (13, 'BILL-202511-0013',  1,  7, 1, '2025-12-01', '2025-12-16',   80.00,   440.00,  90.00,   22.00, 'Issued'),
    (14, 'BILL-202511-0014', 18,  8, 1, '2025-12-01', '2025-12-16',  110.00,   605.00,  90.00,   30.25, 'Issued'),
    (15, 'BILL-202512-0015',  1, 15, 2, '2026-01-01', '2026-01-16',   90.00,   540.00, 100.00,   27.00, 'Issued');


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
