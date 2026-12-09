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
| `tariff_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique tariff plan identifier_ |
| _column_2_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 4. `Meters` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `meter_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique meter identifier_ |
| `consumer_id` | _e.g., INT_ | NO | FK | `REFERENCES Consumers(consumer_id)` | _Consumer owning the meter_ |
| `tariff_id` | _e.g., INT_ | NO | FK | `REFERENCES Tariff_Plans(tariff_id)` | _Applicable tariff plan_ |
| _column_4_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 5. `Meter_Readings` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `reading_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique reading identifier_ |
| `meter_id` | _e.g., INT_ | NO | FK | `REFERENCES Meters(meter_id)` | _Meter being read_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 6. `Bills` (Member 3)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `bill_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique bill identifier_ |
| `reading_id` | _e.g., INT_ | NO | FK | `REFERENCES Meter_Readings(reading_id)` | _Source meter reading_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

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
