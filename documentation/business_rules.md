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
| BR-2.1 | Each meter has a unique meter number and belongs to an existing consumer. | `UNIQUE (meter_number)` and `Meters.consumer_id` foreign key |
| BR-2.2 | Meter numbers, meter types, and tariff names must contain nonblank text. Meter status must be Active or Inactive and defaults to Active. | `NOT NULL`, `CHECK` constraints, and `DEFAULT 'Active'` |
| BR-2.3 | Tariffs use the same three consumer categories as `Consumers`. Their per-unit rates and fixed charges must be nonnegative. | `CHECK` constraints on `consumer_type`, `rate_per_unit`, and `fixed_charge` |
| BR-2.4 | Each tariff category can have only one plan starting on a given date. The end date is inclusive and must be on or after the start date. A missing end date marks an open-ended plan. | `UNIQUE (consumer_type, effective_from)` and `CHECK (effective_to IS NULL OR effective_to >= effective_from)` |
| BR-2.5 | A meter can have one reading per calendar month. The previous reading must be nonnegative, and the current reading must be at least the previous reading. | Unique functional index on `meter_id` and `EXTRACT(YEAR_MONTH FROM reading_date)` and `CHECK` constraints on readings |
| BR-2.6 | Units consumed equal the current reading minus the previous reading. | `units_consumed` stored generated column |
| BR-2.7 | A tariff applies when its category matches the consumer's and its effective period includes the reading date. If periods overlap, the lookup returns the plan with the latest start date. Readings without an eligible plan remain visible with `NULL` tariff fields. | Date and category predicates in the tariff lookup (`07_queries.sql` Section 2) |

## 3. Billing Rules (Member 3)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-3.1 | **One-to-One Meter Reading Billing:** Every bill must reference a valid `Meter_Readings.reading_id`, and at most one bill may be generated for a given meter reading. | `reading_id INT NOT NULL` + `FOREIGN KEY (fk_bills_reading)` + `UNIQUE (uq_bills_reading)` |
| BR-3.2 | **Unique Non-Blank Bill Number:** Every bill must carry a non-empty, globally unique invoice identifier (`bill_number`). | `bill_number VARCHAR(30) NOT NULL` + `UNIQUE (uq_bills_number)` + `CHECK (chk_bills_number_nonempty)` |
| BR-3.3 | **Valid Consumer & Tariff References:** Every bill must link to an existing consumer in `Consumers` and an existing tariff plan in `Tariff_Plans`. During bill generation, the billed `consumer_id` must match the meter owner (`Meters.consumer_id`) and the selected tariff must match `consumer_type` and cover `reading_date` (`effective_from <= reading_date <= effective_to`). | `FOREIGN KEY (fk_bills_consumer)`, `FOREIGN KEY (fk_bills_tariff)`, bill-generation `JOIN`/predicate logic (`07_queries.sql` Q3.2), and consistency verification (`08_integrity_testing.sql` `TC-3.19`) |
| BR-3.4 | **Due Date Validity:** A bill's payment `due_date` cannot precede its `bill_date`. | `CHECK (due_date >= bill_date)` (`chk_bills_due_date`) |
| BR-3.5 | **Non-Negative Units & Charge Components:** `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, and `total_amount` must all be non-negative (`>= 0`). | `CHECK` constraints (`chk_bills_units_nonneg`, `chk_bills_energy_nonneg`, `chk_bills_fixed_nonneg`, `chk_bills_tax_nonneg`, `chk_bills_total_nonneg`) |
| BR-3.6 | **Computed Total Payable:** `total_amount` is strictly `energy_charges + fixed_charges + tax_amount`, where `energy_charges = units_billed * rate_per_unit`, `fixed_charges = Tariff_Plans.fixed_charge`, and `tax_amount` defaults to `0.00` (5% Electricity Duty on `energy_charges` in sample data). | `total_amount DECIMAL(10, 2) GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED` |
| BR-3.7 | **Historical Snapshot Preservation:** Billed units and charge amounts are stored on `Bills` at generation time so subsequent `Tariff_Plans` edits never alter historical bills. | Stored snapshot columns (`units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, `total_amount`) in `Bills` |
| BR-3.8 | **Bill Lifecycle Status vs. Payment Status:** `bill_status` tracks invoice lifecycle (`'Draft'`, `'Issued'`, `'Cancelled'`, defaulting to `'Issued'`), while payment settlement status (`'Unpaid'`, `'Partially Paid'`, `'Fully Paid'`) is derived dynamically in Member 4's `vw_outstanding_dues`. | `DEFAULT 'Issued'` + `CHECK (bill_status IN ('Draft', 'Issued', 'Cancelled'))` (`chk_bills_status`) |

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
| `Consumers` | `Meters` | `consumer_id` | `RESTRICT` | `CASCADE` | Keeps the consumer record for every assigned meter and propagates consumer ID updates. |
| `Meters` | `Meter_Readings` | `meter_id` | `RESTRICT` | `CASCADE` | Keeps the meter record for every reading and propagates meter ID updates. |
| `Consumers` | `Bills` | `consumer_id` | `RESTRICT` | `CASCADE` | Prevents deleting a consumer who has generated bills; cascades `consumer_id` updates. |
| `Meter_Readings` | `Bills` | `reading_id` | `RESTRICT` | `CASCADE` | Prevents deleting a meter reading once a bill has been generated for it; cascades `reading_id` updates. |
| `Tariff_Plans` | `Bills` | `tariff_id` | `RESTRICT` | `CASCADE` | Prevents deleting a tariff plan referenced by historical bills; cascades `tariff_id` updates. |
| `Bills` | `Payments` | `bill_id` | `RESTRICT` | `CASCADE` | Prevents deleting any bill that already has recorded payments (preserving the financial audit trail); cascades `bill_id` updates if ever reassigned. |
