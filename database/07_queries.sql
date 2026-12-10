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
-- Scope: Consumer CRUD queries, filtering, aggregations, joins, subqueries
-- ============================================================================

-- ----------------------------------------------------------------------------
-- BASIC OPERATIONS
-- ----------------------------------------------------------------------------

-- 1. Display all distribution areas ordered by city and area name
SELECT
    a.area_id,
    a.area_name,
    a.city,
    a.pincode
FROM Areas AS a
ORDER BY a.city ASC, a.area_name ASC;

-- 2. Display all registered consumers ordered by consumer_id
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.email,
    c.connection_date,
    c.consumer_type,
    c.area_id
FROM Consumers AS c
ORDER BY c.consumer_id ASC;

-- 3. Insert a new consumer (uses a dedicated temporary test record so existing
--    sample data 1..24 remains untouched; cleaned up in Query 5)
INSERT INTO Consumers (
    consumer_name,
    address,
    phone_number,
    email,
    connection_date,
    consumer_type,
    area_id
) VALUES (
    'Siddharth Verma',
    'Flat 101, Lotus Residency, Andheri West',
    '+91-9899990101',
    'siddharth.verma.test@example.in',
    '2025-02-01',
    'Domestic',
    1
);

-- 4. Update consumer details (updates only the temporary test consumer inserted
--    in Query 3 using the UNIQUE phone_number key; compatible with SQL_SAFE_UPDATES)
UPDATE Consumers AS c
SET
    c.address       = 'Flat 205, Lotus Residency, Andheri West',
    c.consumer_type = 'Commercial'
WHERE c.phone_number = '+91-9899990101';

-- 5. Delete a consumer safely (deletes only the temporary test consumer via
--    UNIQUE key and LIMIT 1, preserving all core sample consumers 1..24)
DELETE FROM Consumers
WHERE phone_number = '+91-9899990101'
LIMIT 1;

-- 6. Search consumer by consumer_id (Primary Key lookup)
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.email,
    c.connection_date,
    c.consumer_type,
    c.area_id
FROM Consumers AS c
WHERE c.consumer_id = 5;

-- 7. Search consumer by consumer_name (case-insensitive partial pattern match)
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.email,
    c.connection_date,
    c.consumer_type,
    c.area_id
FROM Consumers AS c
WHERE c.consumer_name LIKE '%Patel%';

-- 8. Search consumer by phone_number (UNIQUE index lookup)
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.email,
    c.connection_date,
    c.consumer_type,
    c.area_id
FROM Consumers AS c
WHERE c.phone_number = '+91-9822020008';

-- ----------------------------------------------------------------------------
-- FILTERING
-- ----------------------------------------------------------------------------

-- 9. Display all consumers belonging to a particular area (area_id = 3)
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    c.phone_number,
    c.connection_date,
    c.area_id
FROM Consumers AS c
WHERE c.area_id = 3
ORDER BY c.consumer_id ASC;

-- 10. Display consumers filtered by consumer_type ('Industrial')
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.email,
    c.connection_date,
    c.consumer_type,
    c.area_id
FROM Consumers AS c
WHERE c.consumer_type = 'Industrial'
ORDER BY c.consumer_name ASC;

-- 11. Display consumers connected after a given date ('2022-01-01')
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    c.connection_date,
    c.area_id
FROM Consumers AS c
WHERE c.connection_date > '2022-01-01'
ORDER BY c.connection_date ASC;

-- 12. Display active/inactive consumers (if the column exists)
-- Note: The approved Consumers table in 01_areas_consumers.sql does not contain
-- a connection_status column (operational status is managed on Meters). This
-- metadata query checks information_schema safely without raising a column error.
SELECT
    col.TABLE_NAME   AS table_name,
    col.COLUMN_NAME  AS status_column,
    col.COLUMN_TYPE  AS column_type
FROM information_schema.COLUMNS AS col
WHERE col.TABLE_SCHEMA = 'discom_billing_system'
  AND col.TABLE_NAME   = 'Consumers'
  AND col.COLUMN_NAME IN ('connection_status', 'status');

-- ----------------------------------------------------------------------------
-- AGGREGATION
-- ----------------------------------------------------------------------------

-- 13. Count total registered consumers
SELECT
    COUNT(*) AS total_consumers
FROM Consumers AS c;

-- 14. Count consumers area-wise (includes areas with zero consumers via LEFT JOIN)
SELECT
    a.area_id,
    a.area_name,
    a.city,
    COUNT(c.consumer_id) AS consumer_count
FROM Areas AS a
LEFT JOIN Consumers AS c
    ON a.area_id = c.area_id
GROUP BY a.area_id, a.area_name, a.city
ORDER BY consumer_count DESC, a.area_id ASC;

-- 15. Count consumers category-wise (by consumer_type)
SELECT
    c.consumer_type,
    COUNT(*) AS consumer_count
FROM Consumers AS c
GROUP BY c.consumer_type
ORDER BY consumer_count DESC;

-- 16. Find the area(s) having the maximum number of consumers (handles ties)
SELECT
    a.area_id,
    a.area_name,
    a.city,
    COUNT(c.consumer_id) AS consumer_count
FROM Areas AS a
INNER JOIN Consumers AS c
    ON a.area_id = c.area_id
GROUP BY a.area_id, a.area_name, a.city
HAVING COUNT(c.consumer_id) = (
    SELECT MAX(area_totals.total_count)
    FROM (
        SELECT COUNT(*) AS total_count
        FROM Consumers
        GROUP BY area_id
    ) AS area_totals
)
ORDER BY a.area_id ASC;

-- 17. Display areas having more than 2 consumers using HAVING
SELECT
    a.area_id,
    a.area_name,
    a.city,
    COUNT(c.consumer_id) AS consumer_count
FROM Areas AS a
INNER JOIN Consumers AS c
    ON a.area_id = c.area_id
GROUP BY a.area_id, a.area_name, a.city
HAVING COUNT(c.consumer_id) > 2
ORDER BY consumer_count DESC, a.area_id ASC;

-- ----------------------------------------------------------------------------
-- JOINS
-- ----------------------------------------------------------------------------

-- 18. INNER JOIN between Areas and Consumers (only matched consumer-area pairs)
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    a.area_id,
    a.area_name,
    a.city
FROM Areas AS a
INNER JOIN Consumers AS c
    ON a.area_id = c.area_id
ORDER BY a.area_id ASC, c.consumer_id ASC;

-- 19. LEFT JOIN between Areas and Consumers (lists all areas even if unpopulated)
SELECT
    a.area_id,
    a.area_name,
    a.city,
    a.pincode,
    c.consumer_id,
    c.consumer_name,
    c.consumer_type
FROM Areas AS a
LEFT JOIN Consumers AS c
    ON a.area_id = c.area_id
ORDER BY a.area_id ASC, c.consumer_id ASC;

-- 20. Display each consumer with their full area name, city, and pincode
SELECT
    c.consumer_id,
    c.consumer_name,
    c.address,
    c.phone_number,
    c.consumer_type,
    a.area_name,
    a.city,
    a.pincode
FROM Consumers AS c
INNER JOIN Areas AS a
    ON c.area_id = a.area_id
ORDER BY c.consumer_id ASC;

-- ----------------------------------------------------------------------------
-- ADVANCED QUERIES
-- ----------------------------------------------------------------------------

-- 21. Subquery: Find consumers belonging to the area(s) with the highest consumer count
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    c.phone_number,
    c.area_id
FROM Consumers AS c
WHERE c.area_id IN (
    SELECT area_sub.area_id
    FROM Consumers AS area_sub
    GROUP BY area_sub.area_id
    HAVING COUNT(*) = (
        SELECT MAX(area_counts.cnt)
        FROM (
            SELECT COUNT(*) AS cnt
            FROM Consumers
            GROUP BY area_id
        ) AS area_counts
    )
)
ORDER BY c.area_id ASC, c.consumer_id ASC;

-- 22. Find consumers belonging to areas in a particular city ('Pune')
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    c.phone_number,
    a.area_name,
    a.city,
    a.pincode
FROM Consumers AS c
INNER JOIN Areas AS a
    ON c.area_id = a.area_id
WHERE a.city = 'Pune'
ORDER BY a.area_name ASC, c.consumer_name ASC;

-- 23. Sort all consumers alphabetically by consumer_name
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    c.phone_number,
    c.email,
    c.connection_date
FROM Consumers AS c
ORDER BY c.consumer_name ASC;

-- 24. Find areas that currently have no consumers assigned (anti-join)
SELECT
    a.area_id,
    a.area_name,
    a.city,
    a.pincode
FROM Areas AS a
LEFT JOIN Consumers AS c
    ON a.area_id = c.area_id
WHERE c.consumer_id IS NULL
ORDER BY a.area_id ASC;


-- ============================================================================
-- SECTION 2: Member 2 — Meter, Tariff & Reading Management Queries
-- Scope: Meter assignments, tariff lookups, monthly consumption calculations
-- ============================================================================

-- 2.A. Record the next monthly reading for the sample meter.
-- Use the latest recorded value as the previous reading and inspect the
-- generated units_consumed before rolling back the example.
START TRANSACTION;

INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
SELECT
    m.meter_id,
    LAST_DAY(DATE_ADD(r.reading_date, INTERVAL 1 MONTH)),
    r.current_reading,
    r.current_reading + 25.00
FROM Meters AS m
INNER JOIN Meter_Readings AS r ON r.meter_id = m.meter_id
WHERE m.meter_number = 'DS-MTR-001'
  AND m.meter_status = 'Active'
ORDER BY r.reading_date DESC
LIMIT 1;

SELECT
    reading_id,
    meter_id,
    reading_date,
    previous_reading,
    current_reading,
    units_consumed
FROM Meter_Readings
WHERE reading_id = LAST_INSERT_ID()
  AND ROW_COUNT() = 1;

ROLLBACK;

-- 2.B. Edit the rate on the future Domestic sample tariff and roll back.
-- For an actual rate change after a tariff takes effect, add a new dated plan
-- and end the old plan on the day before the new one starts.
START TRANSACTION;

UPDATE Tariff_Plans
SET rate_per_unit = 7.25
WHERE consumer_type = 'Domestic'
  AND effective_from = '2027-01-01';

SELECT tariff_id, tariff_name, consumer_type, effective_from, rate_per_unit
FROM Tariff_Plans
WHERE consumer_type = 'Domestic'
  AND effective_from = '2027-01-01';

ROLLBACK;

-- Set the reporting month to its first day for Queries 2.C to 2.F.
SET @member2_report_month = '2025-12-01';

-- 2.C. Show the month's consumption for each meter.
SELECT
    reading_month,
    consumer_id,
    consumer_name,
    meter_number,
    reading_date,
    previous_reading,
    current_reading,
    units_consumed
FROM vw_monthly_meter_consumption
WHERE reading_month = @member2_report_month
ORDER BY consumer_id, meter_number;

-- 2.D. Find the highest-consuming consumers for the month, including ties.
-- Sum across each consumer's meters before ranking.
WITH monthly_consumer_totals AS (
    SELECT consumer_id, consumer_name, SUM(units_consumed) AS total_units
    FROM vw_monthly_meter_consumption
    WHERE reading_month = @member2_report_month
    GROUP BY consumer_id, consumer_name
), ranked_consumers AS (
    SELECT
        consumer_id,
        consumer_name,
        total_units,
        DENSE_RANK() OVER (ORDER BY total_units DESC) AS consumption_rank
    FROM monthly_consumer_totals
)
SELECT consumer_id, consumer_name, total_units
FROM ranked_consumers
WHERE consumption_rank = 1
ORDER BY consumer_id;

-- 2.E. Show monthly statistics for categories consuming at least 200 units.
SELECT
    reading_month,
    consumer_type,
    SUM(units_consumed) AS total_units,
    ROUND(AVG(units_consumed), 2) AS average_units_per_reading,
    MAX(units_consumed) AS highest_reading_units,
    MIN(units_consumed) AS lowest_reading_units,
    COUNT(*) AS reading_count
FROM vw_monthly_meter_consumption
WHERE reading_month = @member2_report_month
GROUP BY reading_month, consumer_type
HAVING SUM(units_consumed) >= 200
ORDER BY total_units DESC, consumer_type;

-- 2.F. Look up the tariff applicable to each reading's date and consumer type.
-- Choose the latest eligible start date and show NULL when no tariff matches.
SELECT
    r.reading_id,
    r.reading_date,
    c.consumer_name,
    c.consumer_type,
    m.meter_number,
    r.units_consumed,
    t.tariff_id,
    t.tariff_name,
    t.rate_per_unit,
    t.fixed_charge
FROM Meter_Readings AS r
INNER JOIN Meters AS m ON m.meter_id = r.meter_id
INNER JOIN Consumers AS c ON c.consumer_id = m.consumer_id
LEFT JOIN Tariff_Plans AS t ON t.tariff_id = (
    SELECT eligible.tariff_id
    FROM Tariff_Plans AS eligible
    WHERE eligible.consumer_type = c.consumer_type
      AND eligible.effective_from <= r.reading_date
      AND (eligible.effective_to IS NULL OR eligible.effective_to >= r.reading_date)
    ORDER BY eligible.effective_from DESC
    LIMIT 1
)
WHERE r.reading_date >= @member2_report_month
  AND r.reading_date < DATE_ADD(@member2_report_month, INTERVAL 1 MONTH)
ORDER BY r.reading_date, m.meter_number, r.reading_id;


-- ============================================================================
-- SECTION 3: Member 3 — Bill Generation & Billing Management Queries
-- Scope: Bill generation logic, electricity charge calculations, monthly reports
-- ============================================================================

-- ----------------------------------------------------------------------------
-- BASIC OPERATIONS (Queries 3.1 - 3.8)
-- ----------------------------------------------------------------------------

-- Query 3.1: Display all generated bills ordered by bill_id
SELECT
    b.bill_id,
    b.bill_number,
    b.consumer_id,
    b.reading_id,
    b.tariff_id,
    b.bill_date,
    b.due_date,
    b.units_billed,
    b.energy_charges,
    b.fixed_charges,
    b.tax_amount,
    b.total_amount,
    b.bill_status
FROM Bills AS b
ORDER BY b.bill_id ASC;

-- Query 3.2: Insert a test bill using automated bill generation logic
-- Purpose:   Inserts an isolated temporary reading for Meter 1 (Jan 2026) and
--            generates a Draft bill by looking up the consumer via Meters and
--            selecting the tariff valid for consumer_type and reading_date.
--            NOT EXISTS prevents duplicate billing for the same reading_id.
-- Note:      Cleaned up safely in Query 3.4 so baseline sample data stays intact.
INSERT INTO Meter_Readings (meter_id, reading_date, previous_reading, current_reading)
VALUES (1, '2026-01-31', 1700.00, 1900.00);

SET @m3_test_reading_id = LAST_INSERT_ID();

INSERT INTO Bills (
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
)
SELECT
    'BILL-TEST-202601-9001'                                  AS bill_number,
    c.consumer_id                                            AS consumer_id,
    r.reading_id                                             AS reading_id,
    t.tariff_id                                              AS tariff_id,
    '2026-02-01'                                             AS bill_date,
    '2026-02-16'                                             AS due_date,
    r.units_consumed                                         AS units_billed,
    ROUND(r.units_consumed * t.rate_per_unit, 2)             AS energy_charges,
    t.fixed_charge                                           AS fixed_charges,
    ROUND((r.units_consumed * t.rate_per_unit) * 0.05, 2)    AS tax_amount,
    'Draft'                                                  AS bill_status
FROM Meter_Readings AS r
INNER JOIN Meters AS m
    ON r.meter_id = m.meter_id
INNER JOIN Consumers AS c
    ON m.consumer_id = c.consumer_id
INNER JOIN Tariff_Plans AS t
    ON t.tariff_id = (
        SELECT eligible.tariff_id
        FROM Tariff_Plans AS eligible
        WHERE eligible.consumer_type = c.consumer_type
          AND eligible.effective_from <= r.reading_date
          AND (eligible.effective_to IS NULL OR eligible.effective_to >= r.reading_date)
        ORDER BY eligible.effective_from DESC
        LIMIT 1
    )
WHERE r.reading_id = @m3_test_reading_id
  AND NOT EXISTS (
      SELECT 1
      FROM Bills AS existing_bill
      WHERE existing_bill.reading_id = r.reading_id
  );

-- Verify the newly generated test bill
SELECT
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    units_billed, energy_charges, fixed_charges, tax_amount, total_amount, bill_status
FROM Bills
WHERE bill_number = 'BILL-TEST-202601-9001';

-- Query 3.3: Update bill details (issue the Draft test bill & extend due_date)
-- Note:      Uses UNIQUE bill_number so it works cleanly under SQL_SAFE_UPDATES = 1.
UPDATE Bills
SET
    bill_status = 'Issued',
    due_date    = '2026-02-20'
WHERE bill_number = 'BILL-TEST-202601-9001';

-- Query 3.4: Delete an isolated test bill where FK dependencies permit
-- Purpose:   Deletes ONLY the temporary test bill created in Query 3.2 (which
--            has zero Payments referencing it, so ON DELETE RESTRICT permits
--            deletion) and removes the temporary test reading by Primary Key.
DELETE FROM Bills
WHERE bill_number = 'BILL-TEST-202601-9001';

DELETE FROM Meter_Readings
WHERE reading_id = @m3_test_reading_id;

-- Query 3.5: Search bills by bill_id (Primary Key lookup)
SELECT
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges,
    tax_amount, total_amount, bill_status
FROM Bills
WHERE bill_id = 1;

-- Query 3.6: Search bills by bill_number (UNIQUE key lookup)
SELECT
    bill_id, bill_number, consumer_id, reading_id, tariff_id,
    bill_date, due_date, units_billed, energy_charges, fixed_charges,
    tax_amount, total_amount, bill_status
FROM Bills
WHERE bill_number = 'BILL-202512-0006';

-- Query 3.7: Display high-value bills using WHERE (>= 5000.00)
SELECT
    bill_id,
    bill_number,
    consumer_id,
    bill_date,
    due_date,
    units_billed,
    total_amount,
    bill_status
FROM Bills
WHERE total_amount >= 5000.00
ORDER BY bill_id ASC;

-- Query 3.8: Sort bills using ORDER BY (highest total_amount first, then bill_date)
SELECT
    bill_id,
    bill_number,
    consumer_id,
    bill_date,
    units_billed,
    total_amount,
    bill_status
FROM Bills
ORDER BY total_amount DESC, bill_date ASC;

-- ----------------------------------------------------------------------------
-- BILLING REPORTS & AGGREGATIONS (Queries 3.9 - 3.21)
-- ----------------------------------------------------------------------------

-- Query 3.9: Display all bills of a particular consumer (consumer_id = 1)
SELECT
    b.bill_id,
    b.bill_number,
    b.bill_date,
    b.due_date,
    b.units_billed,
    b.energy_charges,
    b.fixed_charges,
    b.tax_amount,
    b.total_amount,
    b.bill_status
FROM Bills AS b
WHERE b.consumer_id = 1
ORDER BY b.bill_date ASC, b.bill_id ASC;

-- Query 3.10: Display monthly bills for a specific billing cycle (January 2026 bills)
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_name,
    c.consumer_type,
    b.bill_date,
    b.due_date,
    b.units_billed,
    b.total_amount,
    b.bill_status
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE DATE_FORMAT(b.bill_date, '%Y-%m') = '2026-01'
ORDER BY b.bill_id ASC;

-- Query 3.11: Display bills generated within a specific date range
SELECT
    b.bill_id,
    b.bill_number,
    b.consumer_id,
    b.bill_date,
    b.due_date,
    b.units_billed,
    b.total_amount
FROM Bills AS b
WHERE b.bill_date BETWEEN '2025-12-01' AND '2025-12-31'
ORDER BY b.bill_date ASC, b.bill_id ASC;

-- Query 3.12: Display bills filtered and summarized by consumer type
SELECT
    c.consumer_type,
    COUNT(b.bill_id)                AS bill_count,
    SUM(b.units_billed)             AS total_units_billed,
    SUM(b.energy_charges)           AS total_energy_charges,
    SUM(b.fixed_charges)            AS total_fixed_charges,
    SUM(b.tax_amount)               AS total_tax_amount,
    SUM(b.total_amount)             AS total_billed_amount,
    ROUND(AVG(b.total_amount), 2)   AS average_bill_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
GROUP BY c.consumer_type
ORDER BY total_billed_amount DESC;

-- Query 3.13: Display the highest bill (using MAX() and subquery to handle ties)
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_name,
    c.consumer_type,
    b.bill_date,
    b.units_billed,
    b.total_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE b.total_amount = (
    SELECT MAX(total_amount)
    FROM Bills
);

-- Query 3.14: Display the lowest bill (using MIN() and subquery to handle ties)
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_name,
    c.consumer_type,
    b.bill_date,
    b.units_billed,
    b.total_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE b.total_amount = (
    SELECT MIN(total_amount)
    FROM Bills
);

-- Query 3.15: Calculate average bill amount and overall billing summary
-- (Demonstrates COUNT, SUM, AVG, MIN, MAX in one consolidated report)
SELECT
    COUNT(*)                      AS total_bills_generated,
    SUM(units_billed)             AS total_units_billed,
    SUM(energy_charges)           AS total_energy_charges,
    SUM(fixed_charges)            AS total_fixed_charges,
    SUM(tax_amount)               AS total_tax_amount,
    SUM(total_amount)             AS total_billing_amount,
    ROUND(AVG(total_amount), 2)   AS average_bill_amount,
    MIN(total_amount)             AS minimum_bill_amount,
    MAX(total_amount)             AS maximum_bill_amount
FROM Bills;

-- Query 3.16: Display bills grouped by bill_status
SELECT
    bill_status,
    COUNT(*)            AS bill_count,
    SUM(units_billed)   AS total_units_billed,
    SUM(total_amount)   AS total_billed_amount
FROM Bills
GROUP BY bill_status
ORDER BY bill_status ASC;

-- Query 3.17: Group total billing by billing month (YEAR-MONTH of bill_date)
SELECT
    DATE_FORMAT(bill_date, '%Y-%m') AS billing_month,
    COUNT(*)                        AS bill_count,
    SUM(units_billed)               AS monthly_units_billed,
    SUM(energy_charges)             AS monthly_energy_charges,
    SUM(fixed_charges)              AS monthly_fixed_charges,
    SUM(tax_amount)                 AS monthly_tax_amount,
    SUM(total_amount)               AS monthly_total_billed
FROM Bills
GROUP BY DATE_FORMAT(bill_date, '%Y-%m')
ORDER BY billing_month ASC;

-- Query 3.18: Group total billing by consumer
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    COUNT(b.bill_id)              AS total_bills,
    SUM(b.units_billed)           AS total_units_billed,
    SUM(b.total_amount)           AS total_billed_amount,
    ROUND(AVG(b.total_amount), 2) AS avg_bill_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
GROUP BY c.consumer_id, c.consumer_name, c.consumer_type
ORDER BY total_billed_amount DESC, c.consumer_id ASC;

-- Query 3.19: Use HAVING to filter consumers whose total billed exceeds 5000.00
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    COUNT(b.bill_id)    AS bill_count,
    SUM(b.total_amount) AS total_billed_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
GROUP BY c.consumer_id, c.consumer_name, c.consumer_type
HAVING SUM(b.total_amount) > 5000.00
ORDER BY total_billed_amount DESC;

-- ----------------------------------------------------------------------------
-- JOIN OPERATIONS (Queries 3.20 - 3.25)
-- ----------------------------------------------------------------------------

-- Query 3.20: INNER JOIN Bills and Meter_Readings
-- Purpose:    Verifies that billed units match measured reading consumption.
SELECT
    b.bill_id,
    b.bill_number,
    r.reading_id,
    r.meter_id,
    r.reading_date,
    r.previous_reading,
    r.current_reading,
    r.units_consumed,
    b.units_billed,
    b.total_amount
FROM Bills AS b
INNER JOIN Meter_Readings AS r
    ON b.reading_id = r.reading_id
ORDER BY b.bill_id ASC;

-- Query 3.21: INNER JOIN Bills and Tariff_Plans
-- Purpose:    Compares historical billed amounts against tariff rate metadata.
SELECT
    b.bill_id,
    b.bill_number,
    b.bill_date,
    t.tariff_id,
    t.tariff_name,
    t.consumer_type,
    t.rate_per_unit,
    t.fixed_charge  AS plan_fixed_charge,
    b.units_billed,
    b.energy_charges,
    b.fixed_charges AS billed_fixed_charges,
    b.tax_amount,
    b.total_amount
FROM Bills AS b
INNER JOIN Tariff_Plans AS t
    ON b.tariff_id = t.tariff_id
ORDER BY b.bill_id ASC;

-- Query 3.22: Multi-table JOIN across Bills, Meter_Readings, Meters, and Consumers
-- Purpose:    Produces consumer-wise billing details with meter and reading data.
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    m.meter_number,
    r.reading_date,
    r.units_consumed,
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
ORDER BY c.consumer_id ASC, r.reading_date ASC;

-- Query 3.23: Monthly billing details report using vw_monthly_bill_details
SELECT
    DATE_FORMAT(reading_date, '%Y-%m') AS reading_month,
    bill_number,
    consumer_name,
    consumer_type,
    meter_number,
    tariff_name,
    units_consumed,
    total_amount,
    bill_status
FROM vw_monthly_bill_details
ORDER BY reading_month ASC, total_amount DESC;

-- Query 3.24: LEFT JOIN Meter_Readings and Bills to identify unbilled readings
-- Purpose:    Lists all meter readings and highlights any reading lacking a bill.
--             (All 15 sample readings are billed, so bill_state = 'Billed'.)
SELECT
    r.reading_id,
    m.meter_number,
    c.consumer_name,
    r.reading_date,
    r.units_consumed,
    b.bill_id,
    b.bill_number,
    CASE
        WHEN b.bill_id IS NULL THEN 'Unbilled Reading'
        ELSE 'Billed'
    END AS billing_state
FROM Meter_Readings AS r
INNER JOIN Meters AS m
    ON r.meter_id = m.meter_id
INNER JOIN Consumers AS c
    ON m.consumer_id = c.consumer_id
LEFT JOIN Bills AS b
    ON r.reading_id = b.reading_id
ORDER BY r.reading_id ASC;

-- Audit variant: return ONLY unbilled readings (0 rows expected when fully billed)
SELECT
    r.reading_id,
    r.meter_id,
    r.reading_date,
    r.units_consumed
FROM Meter_Readings AS r
LEFT JOIN Bills AS b
    ON r.reading_id = b.reading_id
WHERE b.bill_id IS NULL;

-- Query 3.25: RIGHT JOIN Bills with Tariff_Plans & UNION demonstration
-- Purpose:    RIGHT JOIN shows all tariff plans (including unused 'Domestic 2027').
--             UNION combines Domestic and Commercial bills into a categorized list.
SELECT
    t.tariff_id,
    t.tariff_name,
    t.consumer_type,
    t.effective_from,
    COUNT(b.bill_id)                AS bills_using_tariff,
    COALESCE(SUM(b.total_amount), 0.00) AS total_billed_under_tariff
FROM Bills AS b
RIGHT JOIN Tariff_Plans AS t
    ON b.tariff_id = t.tariff_id
GROUP BY t.tariff_id, t.tariff_name, t.consumer_type, t.effective_from
ORDER BY t.tariff_id ASC;

SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_type,
    b.total_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE c.consumer_type = 'Domestic'
UNION
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_type,
    b.total_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE c.consumer_type = 'Commercial'
ORDER BY consumer_type ASC, bill_id ASC;

-- ----------------------------------------------------------------------------
-- NESTED QUERIES & SUBQUERIES (Queries 3.26 - 3.30)
-- ----------------------------------------------------------------------------

-- Query 3.26: Bills greater than the average bill amount
SELECT
    b.bill_id,
    b.bill_number,
    c.consumer_name,
    c.consumer_type,
    b.bill_date,
    b.total_amount
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
WHERE b.total_amount > (
    SELECT AVG(total_amount)
    FROM Bills
)
ORDER BY b.total_amount DESC;

-- Query 3.27: Consumers whose total billed amount exceeds the average consumer total
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type,
    SUM(b.total_amount) AS consumer_total_billed
FROM Bills AS b
INNER JOIN Consumers AS c
    ON b.consumer_id = c.consumer_id
GROUP BY c.consumer_id, c.consumer_name, c.consumer_type
HAVING SUM(b.total_amount) > (
    SELECT AVG(consumer_totals.total_billed)
    FROM (
        SELECT SUM(total_amount) AS total_billed
        FROM Bills
        GROUP BY consumer_id
    ) AS consumer_totals
)
ORDER BY consumer_total_billed DESC;

-- Query 3.28: IN subquery — Bills generated under tariffs with rate_per_unit >= 8.00
SELECT
    b.bill_id,
    b.bill_number,
    b.consumer_id,
    b.tariff_id,
    b.units_billed,
    b.total_amount
FROM Bills AS b
WHERE b.tariff_id IN (
    SELECT t.tariff_id
    FROM Tariff_Plans AS t
    WHERE t.rate_per_unit >= 8.00
)
ORDER BY b.total_amount DESC;

-- Query 3.29: EXISTS subquery — Consumers who have at least one generated bill
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type
FROM Consumers AS c
WHERE EXISTS (
    SELECT 1
    FROM Bills AS b
    WHERE b.consumer_id = c.consumer_id
)
ORDER BY c.consumer_id ASC;

-- Query 3.30: NOT EXISTS subquery — Consumers who have no generated bills yet
SELECT
    c.consumer_id,
    c.consumer_name,
    c.consumer_type
FROM Consumers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM Bills AS b
    WHERE b.consumer_id = c.consumer_id
)
ORDER BY c.consumer_id ASC;

-- ----------------------------------------------------------------------------
-- SAFE DDL DEMONSTRATION: CREATE / ALTER / DROP TEMPORARY TABLE (Query 3.31)
-- Purpose: Demonstrates ALTER and DROP safely on a session-scoped temporary
--          billing staging table without modifying any permanent project table.
-- ----------------------------------------------------------------------------
CREATE TEMPORARY TABLE tmp_billing_staging (
    staging_id   INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    bill_number  VARCHAR(30)    NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL
);

ALTER TABLE tmp_billing_staging
    ADD COLUMN billing_remarks VARCHAR(100) NULL DEFAULT 'Verified';

DROP TEMPORARY TABLE IF EXISTS tmp_billing_staging;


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
