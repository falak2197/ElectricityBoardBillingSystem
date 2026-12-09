# Business Rules

> **Instructions:** List every domain rule and database constraint that governs how data is inserted, calculated, and validated in `discom_billing_system`. Each rule should correspond to MySQL constraints (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `NOT NULL`) or query logic.

## 1. Area & Consumer Rules (Member 1)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-1.1 | **Valid Area Assignment:** Every registered consumer must belong to an existing distribution area in `Areas`. | `Consumers.area_id INT NOT NULL` + `FOREIGN KEY (fk_consumers_area) REFERENCES Areas(area_id)` |
| BR-1.2 | **Unique Consumer Identifier:** Every consumer account must have a unique numeric `consumer_id` for internal tracking and downstream references (`Meters`, `Bills`). | `PRIMARY KEY (pk_consumers)` with `AUTO_INCREMENT` |
| BR-1.3 | **Unique & Formatted Phone Number:** Each consumer must provide a unique contact phone number containing 7 to 15 valid characters (`0-9`, `+`, `-`, space). | `phone_number VARCHAR(15) NOT NULL` + `UNIQUE (uq_consumers_phone)` + `CHECK (chk_consumers_phone_format)` |
| BR-1.4 | **Unique & Formatted Email Address:** Email is optional (`NULL` permitted), but any non-null email address must be unique across all consumers and follow basic `local@domain.tld` format. | `email VARCHAR(100) NULL` + `UNIQUE (uq_consumers_email)` + `CHECK (chk_consumers_email_format)` |
| BR-1.5 | **Valid Consumer Type:** A consumer's connection category must strictly be `'Domestic'`, `'Commercial'`, or `'Industrial'`. | `consumer_type VARCHAR(20) NOT NULL` + `CHECK (consumer_type IN ('Domestic', 'Commercial', 'Industrial'))` (`chk_consumers_type`) |
| BR-1.6 | **Area Deletion Restriction:** A distribution area cannot be deleted if one or more consumers are currently assigned to it; primary key updates cascade cleanly. | `ON DELETE RESTRICT ON UPDATE CASCADE` on `fk_consumers_area` |
| BR-1.7 | **Mandatory Registration Fields & Duplicate Area Prevention:** All mandatory attributes (`area_name`, `city`, `pincode`; `consumer_name`, `address`, `phone_number`, `connection_date`, `consumer_type`, `area_id`) must be non-null and non-empty (no whitespace-only strings). Pincodes must be 5–10 digits, and duplicate `(area_name, city, pincode)` entries are disallowed. | `NOT NULL` constraints + `CHECK` constraints (`chk_areas_*`, `chk_consumers_name_nonempty`, `chk_consumers_address_nonempty`) + `UNIQUE (uq_areas_location)` |
| BR-1.8 | **Connection Date Validation:** Every consumer must have a valid calendar `connection_date` (`YYYY-MM-DD`). Because MySQL 8.0 disallows non-deterministic functions such as `CURDATE()` inside `CHECK` constraints, date-cutoff filtering is handled at the query level. | `connection_date DATE NOT NULL` (MySQL `DATE` validation) + date-filtering queries in `07_queries.sql` |

## 2. Meter, Tariff & Meter Reading Rules (Member 2)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-2.1 | _e.g., Meter serial number must be unique._ | `UNIQUE` constraint |
| BR-2.2 | _e.g., Current reading must be greater than or equal to previous reading._ | `CHECK` constraint |
| BR-2.3 | _e.g., Only one reading per meter per billing month/year._ | Composite `UNIQUE` constraint |

## 3. Billing Rules (Member 3)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-3.1 | _e.g., A bill must reference a valid meter reading._ | `FOREIGN KEY` + `UNIQUE` |
| BR-3.2 | _e.g., Due date cannot precede the bill date._ | `CHECK (due_date >= bill_date)` |
| BR-3.3 | _e.g., Total bill amount must be non-negative._ | `CHECK` constraint |

## 4. Payment & Outstanding Dues Rules (Member 4)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-4.1 | Every payment must reference an existing electricity bill in `Bills`. | `FOREIGN KEY (bill_id) REFERENCES Bills(bill_id)` (`fk_payments_bill`) |
| BR-4.2 | Payment amount must be strictly positive (`amount_paid > 0`). Zero or negative payments are not allowed. | `CHECK (amount_paid > 0)` (`chk_payments_amount_positive`) |
| BR-4.3 | Only authorized payment channels are accepted: `UPI`, `Cash`, `Card`, or `Net Banking`. | `CHECK (payment_mode IN ('UPI', 'Cash', 'Card', 'Net Banking'))` (`chk_payments_payment_mode`) |
| BR-4.4 | Every payment transaction must have a non-null, unique transaction or receipt reference (`transaction_ref`). | `NOT NULL` + `UNIQUE` (`uq_payments_transaction_ref`) |
| BR-4.5 | `payment_date` and `amount_paid` are mandatory for every payment record. | `NOT NULL` constraints on `payment_date` and `amount_paid` |
| BR-4.6 | Multiple partial payments are permitted against a single bill, provided cumulative payments do not exceed the bill's `total_amount`. | `1 : N` relationship (`Bills` -> `Payments`) + `BEFORE INSERT` / `BEFORE UPDATE` triggers (`trg_payments_prevent_overpayment_ins`, `trg_payments_prevent_overpayment_upd`) |
| BR-4.7 | Outstanding dues are derived dynamically rather than stored redundantly: `Outstanding Dues = Total Bill Amount - Total Successful Payments`. | SQL views (`vw_outstanding_dues`, `vw_unpaid_bills`) and queries in `07_queries.sql` using `COALESCE(SUM(amount_paid), 0.00)` |
| BR-4.8 | Negative outstanding dues (overpayments) must never be silently treated as zero or valid; they are blocked on write and flagged as `'Overpaid (Invalid)'` in audit views/queries. | Overpayment triggers (`SIGNAL SQLSTATE '45000'`) + `CASE` check `< 0` in `vw_outstanding_dues` and `08_integrity_testing.sql` (`TC-4.10`) |

### Payment & Outstanding Dues Rules — Detailed Explanation

1. **Partial Payments & Multiple Installments:**
   - A consumer may settle a bill in a single lump-sum payment or across multiple installments (`1 : N` relationship between `Bills` and `Payments`).
   - Each installment is stored as a separate row in `Payments` with its own `payment_id`, `payment_date`, `amount_paid`, `payment_mode`, and unique `transaction_ref`.
   - Cumulative payments for a bill are tracked via `COALESCE(SUM(p.amount_paid), 0.00)` grouped by `bill_id`.

2. **Allowed Payment Modes:**
   - Only four standardized payment modes are permitted by `chk_payments_payment_mode`:
     - `UPI` (Unified Payments Interface digital transfers)
     - `Cash` (DISCOM counter cash receipts, tracked with a unique counter receipt reference)
     - `Card` (Debit/Credit card payments)
     - `Net Banking` (Online bank transfers)
   - Any other mode value is rejected by MySQL with Error `3819`.

3. **How Bill Payment Status Is Determined:**
   - The `Payments` table records only completed/successful payment transactions (so no redundant per-row status column is stored).
   - Bill-level payment status is derived dynamically in `vw_outstanding_dues` (`database/06_views.sql`) using:
     - **`Overpaid (Invalid)`:** `total_amount - COALESCE(SUM(amount_paid), 0.00) < 0` (flags data anomalies so negative dues are never hidden).
     - **`Fully Paid`:** `total_amount - COALESCE(SUM(amount_paid), 0.00) = 0`.
     - **`Unpaid`:** `COALESCE(SUM(amount_paid), 0.00) = 0` (and `total_amount > 0`).
     - **`Partially Paid`:** `COALESCE(SUM(amount_paid), 0.00) > 0` and `total_amount - COALESCE(SUM(amount_paid), 0.00) > 0`.

4. **Outstanding Dues Calculation:**
   - Formula: `Outstanding Dues = Bills.total_amount - COALESCE(SUM(Payments.amount_paid), 0.00)`.
   - `COALESCE(..., 0.00)` ensures bills with zero rows in `Payments` (`LEFT JOIN`) yield `0.00` paid and `outstanding_amount = total_amount` rather than `NULL`.
   - Consumer-wise and DISCOM-wide totals aggregate payments per `bill_id` first before summing across bills so that bills with multiple payments do not double-count `Bills.total_amount`.
   - `outstanding_amount` is intentionally not stored in `Bills` or `Payments` to preserve 3NF/BCNF and eliminate update anomalies.

## 5. Deletion & Update Policies

<!-- Specify ON DELETE / ON UPDATE behavior (RESTRICT, CASCADE, SET NULL) across all foreign keys and explain why. -->

| Parent Table | Child Table | Foreign Key | ON DELETE | ON UPDATE | Rationale |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Areas` | `Consumers` | `area_id` | `RESTRICT` | `CASCADE` | Prevents accidental deletion of a distribution area while consumers are assigned to it; propagates `area_id` updates automatically. |
| `Consumers` | `Meters` | `consumer_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Tariff_Plans` | `Meters` | `tariff_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Meters` | `Meter_Readings` | `meter_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Meter_Readings` | `Bills` | `reading_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Bills` | `Payments` | `bill_id` | `RESTRICT` | `CASCADE` | Prevents deleting any bill that already has recorded payments (preserving the financial audit trail); cascades `bill_id` updates if ever reassigned. |
