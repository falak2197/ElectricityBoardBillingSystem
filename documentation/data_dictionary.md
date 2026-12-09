# Data Dictionary

> **Instructions:** Maintain a complete attribute-level reference for all 7 tables in `discom_billing_system`. For each table, document every column's MySQL data type, nullability, key type, constraints/defaults, and description. Keep this synchronized with `database/01_*.sql` through `database/04_*.sql`.

---

## 1. `Areas` (Member 1)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `area_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique area identifier_ |
| _column_2_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 2. `Consumers` (Member 1)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `consumer_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique consumer identifier_ |
| `area_id` | _e.g., INT_ | NO | FK | `REFERENCES Areas(area_id)` | _Assigned distribution area_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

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
