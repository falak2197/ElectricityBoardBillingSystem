# Data Dictionary

> **Instructions:** Maintain a complete attribute-level reference for all 7 tables in `discom_billing_system`. For each table, document every column's MySQL data type, nullability, key type, constraints/defaults, and description. Keep this synchronized with `database/01_*.sql` through `database/04_*.sql`.

---

## 1. `Areas` (Member 1)

**Storage Engine:** `InnoDB` | **Charset:** `utf8mb4` (`utf8mb4_unicode_ci`) | **SQL Source:** `database/01_areas_consumers.sql`

| Column Name | Data Type | Size | Key | Nullable | Constraints / Default | Description | Example Value |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `area_id` | `INT` | 4 bytes | PK | NO | `NOT NULL`, `AUTO_INCREMENT`, `PRIMARY KEY (pk_areas)` | Surrogate primary key uniquely identifying each distribution area. | `1` |
| `area_name` | `VARCHAR` | 100 | — | NO | `NOT NULL`, `UNIQUE (uq_areas_location)` with `(area_name, city, pincode)`, `CHECK (CHAR_LENGTH(TRIM(area_name)) > 0)` | Name of the distribution locality, sector, or zone. | `Andheri West` |
| `city` | `VARCHAR` | 100 | — | NO | `NOT NULL`, `UNIQUE (uq_areas_location)`, `CHECK (CHAR_LENGTH(TRIM(city)) > 0)`, `INDEX (idx_areas_city)` | City or town in which the distribution area is located. | `Mumbai` |
| `pincode` | `VARCHAR` | 10 | — | NO | `NOT NULL`, `UNIQUE (uq_areas_location)`, `CHECK (pincode REGEXP '^[0-9]{5,10}$')` | Postal/PIN code of the area (stored as string to preserve leading zeros). | `400053` |

## 2. `Consumers` (Member 1)

**Storage Engine:** `InnoDB` | **Charset:** `utf8mb4` (`utf8mb4_unicode_ci`) | **SQL Source:** `database/01_areas_consumers.sql`

| Column Name | Data Type | Size | Key | Nullable | Constraints / Default | Description | Example Value |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `consumer_id` | `INT` | 4 bytes | PK | NO | `NOT NULL`, `AUTO_INCREMENT`, `PRIMARY KEY (pk_consumers)` | Surrogate primary key uniquely identifying each electricity consumer; referenced by `Meters` and `Bills`. | `1` |
| `consumer_name` | `VARCHAR` | 100 | — | NO | `NOT NULL`, `CHECK (CHAR_LENGTH(TRIM(consumer_name)) > 0)` | Full name of the individual or organization holding the electricity connection. | `Aarav Kulkarni` |
| `address` | `VARCHAR` | 255 | — | NO | `NOT NULL`, `CHECK (CHAR_LENGTH(TRIM(address)) > 0)` | Service and billing street address where electricity is supplied. | `Flat 402, Sea Breeze Apartments, Lokhandwala, Andheri West` |
| `phone_number` | `VARCHAR` | 15 | UQ | NO | `NOT NULL`, `UNIQUE (uq_consumers_phone)`, `CHECK (phone_number REGEXP '^[0-9+ -]{7,15}$')` | Unique primary contact phone number of the consumer. | `+91-9820110001` |
| `email` | `VARCHAR` | 100 | UQ | YES | `DEFAULT NULL`, `UNIQUE (uq_consumers_email)`, `CHECK (email IS NULL OR email LIKE '%_@_%._%')` | Optional unique email address for consumer correspondence; multiple `NULL` values allowed. | `aarav.kulkarni@example.in` |
| `connection_date` | `DATE` | 3 bytes | — | NO | `NOT NULL` | Calendar date (`YYYY-MM-DD`) on which the electricity connection was registered/activated. | `2020-03-15` |
| `consumer_type` | `VARCHAR` | 20 | — | NO | `NOT NULL`, `CHECK (consumer_type IN ('Domestic', 'Commercial', 'Industrial'))`, `INDEX (idx_consumers_type)` | Tariff classification category of the consumer connection. | `Domestic` |
| `area_id` | `INT` | 4 bytes | FK | NO | `NOT NULL`, `FOREIGN KEY (fk_consumers_area) REFERENCES Areas(area_id) ON DELETE RESTRICT ON UPDATE CASCADE`, `INDEX (idx_consumers_area_id)` | Foreign key identifying the distribution area assigned to the consumer. | `1` |

## 3. `Tariff_Plans` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `tariff_id` | `INT` | NO | PK | `AUTO_INCREMENT` | Unique tariff plan identifier |
| `tariff_name` | `VARCHAR(100)` | NO | — | Trimmed value must be nonblank | Display name of the plan |
| `consumer_type` | `VARCHAR(20)` | NO | — | Domestic, Commercial, or Industrial. Unique together with `effective_from`. | Category eligible for the plan |
| `rate_per_unit` | `DECIMAL(8,2)` | NO | — | `CHECK (rate_per_unit >= 0)` | Charge in rupees per kilowatt-hour |
| `fixed_charge` | `DECIMAL(10,2)` | NO | — | `CHECK (fixed_charge >= 0)` | Fixed charge in rupees |
| `effective_from` | `DATE` | NO | — | Unique together with `consumer_type` | First date on which the plan applies |
| `effective_to` | `DATE` | YES | — | `DEFAULT NULL`. If supplied, must be on or after `effective_from`. | Last date on which the plan applies. A `NULL` value means the plan is open-ended. |

## 4. `Meters` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `meter_id` | `INT` | NO | PK | `AUTO_INCREMENT` | Unique meter identifier |
| `meter_number` | `VARCHAR(30)` | NO | UQ | `UNIQUE`. Trimmed value must be nonblank. | Meter's identifier as shown on the device |
| `consumer_id` | `INT` | NO | FK | `REFERENCES Consumers(consumer_id) ON DELETE RESTRICT ON UPDATE CASCADE` | Consumer to whom the meter is assigned |
| `installation_date` | `DATE` | NO | — | `NOT NULL` | Date the meter was installed |
| `meter_type` | `VARCHAR(30)` | NO | — | Trimmed value must be nonblank | Type of meter installed |
| `meter_status` | `VARCHAR(10)` | NO | — | Active or Inactive. `DEFAULT 'Active'`. | Current operational status |

## 5. `Meter_Readings` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `reading_id` | `INT` | NO | PK | `AUTO_INCREMENT` | Unique reading identifier |
| `meter_id` | `INT` | NO | FK | `REFERENCES Meters(meter_id) ON DELETE RESTRICT ON UPDATE CASCADE` | Meter being read |
| `reading_date` | `DATE` | NO | — | One reading per meter per calendar month | Date the meter was read |
| `previous_reading` | `DECIMAL(12,2)` | NO | — | `CHECK (previous_reading >= 0)` | Previous cumulative meter value in kilowatt-hours |
| `current_reading` | `DECIMAL(12,2)` | NO | — | `CHECK (current_reading >= previous_reading)` | Current cumulative meter value in kilowatt-hours |
| `units_consumed` | `DECIMAL(12,2)` | YES | — | Stored generated column equal to `current_reading - previous_reading` | Electricity used between the readings in kilowatt-hours |

Both operands are required, so the generated `units_consumed` value is always present. The unique functional index on `meter_id` and `EXTRACT(YEAR_MONTH FROM reading_date)` enforces the monthly limit.

### Member 2 sample data

The sample data covers five tariff plans, eight meters for seven existing consumers, and 15 readings from November and December 2025. It includes active and inactive meters and both closed and open-ended tariff periods. [Sample data script, Section 2](../database/05_sample_data.sql)

| Meter Number | Reading Date | Previous Reading (kWh) | Current Reading (kWh) | Units Consumed (kWh) | Applicable Rate per kWh | Fixed Charge |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| `DS-MTR-001` | `2025-12-31` | 1450.00 | 1700.00 | 250.00 | ₹6.00 | ₹100.00 |

## 6. `Bills` (Member 3)

**Storage Engine:** `InnoDB` | **Charset:** `utf8mb4` (`utf8mb4_unicode_ci`) | **SQL Source:** [`database/03_bills.sql`](../database/03_bills.sql)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `bill_id` | `INT` | NO | PK | `NOT NULL`, `AUTO_INCREMENT`, `PRIMARY KEY (pk_bills)` | Surrogate primary key uniquely identifying each generated electricity bill; referenced by `Payments.bill_id`. |
| `bill_number` | `VARCHAR(30)` | NO | UQ | `NOT NULL`, `UNIQUE (uq_bills_number)`, `CHECK (CHAR_LENGTH(TRIM(bill_number)) > 0)` (`chk_bills_number_nonempty`) | Unique DISCOM invoice number assigned to the bill (e.g., `BILL-202512-0001`). |
| `consumer_id` | `INT` | NO | FK, MUL | `NOT NULL`, `FOREIGN KEY (fk_bills_consumer) REFERENCES Consumers(consumer_id) ON DELETE RESTRICT ON UPDATE CASCADE`, `INDEX (idx_bills_consumer_id)` | Consumer account being billed. |
| `reading_id` | `INT` | NO | FK, UQ | `NOT NULL`, `UNIQUE (uq_bills_reading)`, `FOREIGN KEY (fk_bills_reading) REFERENCES Meter_Readings(reading_id) ON DELETE RESTRICT ON UPDATE CASCADE` | Source meter reading for the bill; `UNIQUE` enforces a 1:1 relationship per meter reading. |
| `tariff_id` | `INT` | NO | FK, MUL | `NOT NULL`, `FOREIGN KEY (fk_bills_tariff) REFERENCES Tariff_Plans(tariff_id) ON DELETE RESTRICT ON UPDATE CASCADE`, `INDEX (idx_bills_tariff_id)` | Tariff plan applied when the bill was generated. |
| `bill_date` | `DATE` | NO | MUL | `NOT NULL`, `INDEX (idx_bills_bill_date)` | Calendar date (`YYYY-MM-DD`) on which the bill was generated/issued. |
| `due_date` | `DATE` | NO | MUL | `NOT NULL`, `CHECK (due_date >= bill_date)` (`chk_bills_due_date`), `INDEX (idx_bills_due_date)` | Payment deadline date; must be on or after `bill_date`. |
| `units_billed` | `DECIMAL(12, 2)` | NO | — | `NOT NULL`, `CHECK (units_billed >= 0)` (`chk_bills_units_nonneg`) | Historical snapshot of electricity units (kWh) billed, matching `Meter_Readings.units_consumed`. |
| `energy_charges` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `CHECK (energy_charges >= 0)` (`chk_bills_energy_nonneg`) | Historical energy charge (`units_billed * rate_per_unit`) in rupees. |
| `fixed_charges` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `CHECK (fixed_charges >= 0)` (`chk_bills_fixed_nonneg`) | Historical fixed monthly charge copied from `Tariff_Plans.fixed_charge` at billing time. |
| `tax_amount` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `DEFAULT 0.00`, `CHECK (tax_amount >= 0)` (`chk_bills_tax_nonneg`) | Applicable electricity duty/tax in rupees (5% of `energy_charges` in sample data). |
| `total_amount` | `DECIMAL(10, 2)` | NO | — | `GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED`, `CHECK (total_amount >= 0)` (`chk_bills_total_nonneg`) | Total payable bill amount computed automatically by MySQL and stored for indexing/FK trigger checks (`Payments`). |
| `bill_status` | `VARCHAR(20)` | NO | MUL | `NOT NULL`, `DEFAULT 'Issued'`, `CHECK (bill_status IN ('Draft', 'Issued', 'Cancelled'))` (`chk_bills_status`), `INDEX (idx_bills_status)` | Bill document lifecycle status (`Draft`, `Issued`, or `Cancelled`). Separate from dynamic payment settlement status (`Unpaid`, `Partially Paid`, `Fully Paid`) in `vw_outstanding_dues`. |

### Table-Level Notes (`Bills`)
- **Historical Snapshot Preservation:** `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, and `total_amount` preserve exact billed values so later tariff plan updates never alter previously issued bills.
- **Issuance Status vs. Payment Settlement Status:** `Bills.bill_status` tracks whether the invoice itself is `Draft`, `Issued`, or `Cancelled`, whereas payment settlement (`Unpaid`, `Partially Paid`, `Fully Paid`) is derived dynamically in Member 4's `vw_outstanding_dues`.

## 7. `Payments` (Member 4)

> **Integration Dependency:** `Payments.bill_id` references `Bills(bill_id)` (Member 3). Ensure `Bills.bill_id` uses a matching `INT` data type and signedness before executing `database/04_payments.sql`.

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `payment_id` | `INT` | NO | PK | `AUTO_INCREMENT`, `CONSTRAINT pk_payments` | Unique identifier for each payment transaction |
| `bill_id` | `INT` | NO | FK, MUL | `FOREIGN KEY (bill_id) REFERENCES Bills(bill_id) ON DELETE RESTRICT ON UPDATE CASCADE` (`fk_payments_bill`), indexed (`idx_payments_bill_id`) | Identifier of the electricity bill being paid |
| `payment_date` | `DATE` | NO | MUL | `NOT NULL`, indexed (`idx_payments_payment_date`) | Calendar date on which the payment was received |
| `amount_paid` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `CHECK (amount_paid > 0)` (`chk_payments_amount_positive`) | Monetary amount paid in this transaction (strictly positive) |
| `payment_mode` | `VARCHAR(20)` | NO | MUL | `NOT NULL`, `CHECK (payment_mode IN ('UPI', 'Cash', 'Card', 'Net Banking'))` (`chk_payments_payment_mode`), indexed (`idx_payments_payment_mode`) | Channel used to settle the payment |
| `transaction_ref` | `VARCHAR(50)` | NO | UNI | `NOT NULL`, `UNIQUE` (`uq_payments_transaction_ref`) | Unique payment gateway reference or counter receipt number |

### Table-Level Notes (`Payments`)
- **Indexes:** `pk_payments` (`payment_id`), `uq_payments_transaction_ref` (`transaction_ref`), `idx_payments_bill_id` (`bill_id`), `idx_payments_payment_date` (`payment_date`), and `idx_payments_payment_mode` (`payment_mode`).
- **Triggers:** `trg_payments_prevent_overpayment_ins` (`BEFORE INSERT`) and `trg_payments_prevent_overpayment_upd` (`BEFORE UPDATE`) ensure cumulative `SUM(amount_paid)` for a `bill_id` never exceeds `Bills.total_amount`.
- **Omitted Redundant Columns:** A per-payment `payment_status` column is omitted because `Payments` stores only completed/successful payment transactions; bill-level settlement status (`Fully Paid`, `Partially Paid`, `Unpaid`) and `outstanding_amount` are derived dynamically in `vw_outstanding_dues` (`database/06_views.sql`).
