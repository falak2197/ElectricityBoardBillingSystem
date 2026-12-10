# Member 3 Module Documentation — Monthly Bill Generation and Billing Management

**Project:** Electricity Board (DISCOM) Billing System  
**Database:** `discom_billing_system` (MySQL 8.0+)  
**Module Owner:** Member 3 — Bill Generation & Billing Management  
**Primary Table:** `Bills` (`database/03_bills.sql`)  

---

## 1. Introduction

An Electricity Distribution Company (DISCOM) converts periodic meter consumption records into verifiable financial invoices for Domestic, Commercial, and Industrial consumers. In the `discom_billing_system` relational database, **Member 3** owns the **Monthly Bill Generation and Billing Management** module (`Bills`). This module bridges Member 1's consumer registry (`Consumers`), Member 2's meter, tariff, and reading subsystem (`Meters`, `Tariff_Plans`, `Meter_Readings`), and Member 4's downstream payment and dues tracking subsystem (`Payments`).

---

## 2. Module Purpose

The purpose of the Billing Management module is to:
- Transform each validated monthly reading in `Meter_Readings` into a unique, traceable electricity bill in `Bills`.
- Apply the correct category- and effective-date-matched plan from `Tariff_Plans` to compute itemized charges (`energy_charges`, `fixed_charges`, `tax_amount`, and `total_amount`).
- Persist historical charge snapshots so future tariff revisions never retroactively modify previously issued invoices.
- Expose clean primary-key and numeric structures (`bill_id`, `consumer_id`, `total_amount`) for Member 4's `Payments` table, overpayment prevention triggers, and outstanding dues views.

---

## 3. Module Objectives

1. Finalize and enforce the `Bills` schema in MySQL 8.0+ using `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `NOT NULL`, `DEFAULT`, and `GENERATED ALWAYS AS ... STORED` constraints.
2. Guarantee a strict **1:1** relationship between `Meter_Readings` and `Bills` so no meter reading can be billed twice.
3. Implement accurate SQL bill-generation logic that verifies consumer ownership (`Meters.consumer_id = Bills.consumer_id`) and selects the active tariff for the reading date.
4. Populate 15 realistic, mathematically verified sample bills spanning November 2025 and December 2025 readings across Domestic, Commercial, and Industrial consumers.
5. Provide reusable reporting views (`vw_monthly_bill_details`, `vw_area_billing_summary`), comprehensive operational/analytical SQL queries, and positive/negative integrity tests.
6. Document full relational, functional-dependency, and normalization verification (1NF, 2NF, 3NF, BCNF, lossless join, and dependency preservation).

---

## 4. Scope

### In Scope (Member 3)
- `Bills` table schema, constraints, and indexes (`database/03_bills.sql`).
- 15 sample billing records (`database/05_sample_data.sql`, Section 3).
- Consolidated billing and area-billing summary views (`database/06_views.sql`, Section 3).
- CRUD, reporting, aggregate, join, and subquery SQL scripts (`database/07_queries.sql`, Section 3).
- 19 positive and negative constraint/consistency test cases (`database/08_integrity_testing.sql`, Member 3 blocks).
- Member 3 sections in shared documentation (`data_dictionary.md`, `functional_requirements.md`, `business_rules.md`, `relational_schema.md`, `normalization.md`) and this module report.

### Out of Scope
- Consumer/area registration (`Areas`, `Consumers` — Member 1).
- Meter installation, tariff definitions, and reading capture (`Meters`, `Tariff_Plans`, `Meter_Readings` — Member 2).
- Payment receipts, installment tracking, and outstanding dues views/triggers (`Payments`, `vw_outstanding_dues`, `vw_unpaid_bills` — Member 4).
- Frontend UI or external application servers.

---

## 5. Functional Requirements

| Req ID | Requirement Description | Implementation Mapping | Priority |
| :--- | :--- | :--- | :--- |
| FR-3.1 | **Monthly Bill Generation & Duplicate Prevention:** Generate electricity bills from unbilled `Meter_Readings` while confirming `Meters.consumer_id = Bills.consumer_id` and blocking duplicate bills for the same `reading_id`. | `Bills` (`03_bills.sql`), `05_sample_data.sql` Section 3, `07_queries.sql` Q3.2, Q3.24 | High |
| FR-3.2 | **Tariff Selection & Charge Calculation:** Select the valid tariff matching `Consumers.consumer_type` and `Meter_Readings.reading_date` within `[effective_from, effective_to]`, and compute `energy_charges`, `fixed_charges`, `tax_amount`, and stored `total_amount`. | `Bills`, `Tariff_Plans`, `Meter_Readings` (`03_bills.sql`, `07_queries.sql` Q3.2, Q3.20–Q3.21) | High |
| FR-3.3 | **Historical Snapshot & Lifecycle Management:** Preserve billed units and charge components as historical snapshots, manage `bill_status` (`Draft`, `Issued`, `Cancelled`), search by `bill_id` or `bill_number`, and safely delete isolated unreferenced bills. | `Bills` (`03_bills.sql`, `07_queries.sql` Q3.1, Q3.3–Q3.6) | High |
| FR-3.4 | **Consumer, Monthly, Date-Range & Status Reporting:** Filter bills by consumer, month, date range, consumer category, status, or amount; locate highest, lowest, and above-average bills and unbilled readings. | `07_queries.sql` Q3.7–Q3.14, Q3.16, Q3.24–Q3.30 | Medium |
| FR-3.5 | **Billing Aggregations & Views:** Produce monthly, consumer-wise (`GROUP BY ... HAVING`), and area-wise billing summaries using aggregate functions and SQL views. | `vw_monthly_bill_details`, `vw_area_billing_summary` (`06_views.sql`, `07_queries.sql` Q3.15, Q3.17–Q3.19, Q3.22–Q3.23) | Medium |

---

## 6. Business Rules

| Rule ID | Business Rule | MySQL Enforcement |
| :--- | :--- | :--- |
| BR-3.1 | Every bill must reference an existing `Meter_Readings.reading_id`, and each reading can generate at most one bill (1:1). | `reading_id INT NOT NULL`, `fk_bills_reading`, `uq_bills_reading` |
| BR-3.2 | Every bill must have a unique, non-empty invoice number (`bill_number`). | `bill_number VARCHAR(30) NOT NULL`, `uq_bills_number`, `chk_bills_number_nonempty` |
| BR-3.3 | Every bill must reference valid `Consumers` and `Tariff_Plans` records; the billed consumer must own the meter read, and the tariff must match `consumer_type` and `reading_date`. | `fk_bills_consumer`, `fk_bills_tariff`, `07_queries.sql` Q3.2 join logic, `08_integrity_testing.sql` `TC-3.19` |
| BR-3.4 | `due_date` cannot be earlier than `bill_date`. | `CHECK (due_date >= bill_date)` (`chk_bills_due_date`) |
| BR-3.5 | Units billed and all monetary fields (`energy_charges`, `fixed_charges`, `tax_amount`, `total_amount`) must be `>= 0`. | `chk_bills_units_nonneg`, `chk_bills_energy_nonneg`, `chk_bills_fixed_nonneg`, `chk_bills_tax_nonneg`, `chk_bills_total_nonneg` |
| BR-3.6 | `total_amount` equals `energy_charges + fixed_charges + tax_amount`. | `GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED` |
| BR-3.7 | Historical charge snapshots are stored on `Bills` so subsequent `Tariff_Plans` rate updates do not change issued bills. | Stored snapshot columns in `Bills` |
| BR-3.8 | **Bill Lifecycle vs. Payment Status Separation:** `Bills.bill_status` (`Draft`, `Issued`, `Cancelled`, default `'Issued'`) tracks invoice issuance, whereas payment settlement (`Unpaid`, `Partially Paid`, `Fully Paid`) is derived dynamically by Member 4 in `vw_outstanding_dues`. | `DEFAULT 'Issued'`, `chk_bills_status` (`Bills`); `vw_outstanding_dues` (`06_views.sql` Section 4) |

---

## 7. `Bills` Table Structure

Defined in `database/03_bills.sql` using `InnoDB` and `utf8mb4_unicode_ci`:

```sql
CREATE TABLE IF NOT EXISTS Bills (
    bill_id        INT            NOT NULL AUTO_INCREMENT,
    bill_number    VARCHAR(30)    NOT NULL,
    consumer_id    INT            NOT NULL,
    reading_id     INT            NOT NULL,
    tariff_id      INT            NOT NULL,
    bill_date      DATE           NOT NULL,
    due_date       DATE           NOT NULL,
    units_billed   DECIMAL(12, 2) NOT NULL,
    energy_charges DECIMAL(10, 2) NOT NULL,
    fixed_charges  DECIMAL(10, 2) NOT NULL,
    tax_amount     DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_amount   DECIMAL(10, 2) GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED,
    bill_status    VARCHAR(20)    NOT NULL DEFAULT 'Issued',
    ...
);
```

Supporting indexes on `Bills`:
- `idx_bills_consumer_id (consumer_id)`
- `idx_bills_tariff_id (tariff_id)`
- `idx_bills_bill_date (bill_date)`
- `idx_bills_due_date (due_date)`
- `idx_bills_status (bill_status)`

---

## 8. Data Dictionary

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `bill_id` | `INT` | NO | PK | `NOT NULL`, `AUTO_INCREMENT` | Surrogate primary key; referenced by `Payments.bill_id`. |
| `bill_number` | `VARCHAR(30)` | NO | UQ | `NOT NULL`, `UNIQUE`, non-blank `CHECK` | Unique DISCOM invoice number. |
| `consumer_id` | `INT` | NO | FK, MUL | `NOT NULL`, `FK -> Consumers(consumer_id)` | Billed consumer ID. |
| `reading_id` | `INT` | NO | FK, UQ | `NOT NULL`, `UNIQUE`, `FK -> Meter_Readings(reading_id)` | Source meter reading ID (1:1). |
| `tariff_id` | `INT` | NO | FK, MUL | `NOT NULL`, `FK -> Tariff_Plans(tariff_id)` | Applied tariff plan ID. |
| `bill_date` | `DATE` | NO | MUL | `NOT NULL` | Date the bill was issued. |
| `due_date` | `DATE` | NO | MUL | `NOT NULL`, `CHECK (due_date >= bill_date)` | Payment due date. |
| `units_billed` | `DECIMAL(12, 2)` | NO | — | `NOT NULL`, `CHECK (units_billed >= 0)` | Snapshot of `Meter_Readings.units_consumed`. |
| `energy_charges` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `CHECK (energy_charges >= 0)` | `units_billed * rate_per_unit` at billing time. |
| `fixed_charges` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `CHECK (fixed_charges >= 0)` | Snapshot of `Tariff_Plans.fixed_charge`. |
| `tax_amount` | `DECIMAL(10, 2)` | NO | — | `NOT NULL`, `DEFAULT 0.00`, `CHECK (tax_amount >= 0)` | Applicable electricity duty/tax (`ROUND(energy_charges * 0.05, 2)` in sample data). |
| `total_amount` | `DECIMAL(10, 2)` | NO | — | `GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED` | Stored total payable amount (`>= 0`). |
| `bill_status` | `VARCHAR(20)` | NO | MUL | `NOT NULL`, `DEFAULT 'Issued'`, `CHECK (bill_status IN ('Draft', 'Issued', 'Cancelled'))` | Invoice lifecycle state. |

---

## 9. Primary Key and Foreign Keys

- **Primary Key:** `pk_bills` on `bill_id` (`INT NOT NULL AUTO_INCREMENT`). Referenced by Member 4's `Payments.bill_id`.
- **Foreign Keys:**
  - `fk_bills_consumer`: `Bills(consumer_id) -> Consumers(consumer_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`).
  - `fk_bills_reading`: `Bills(reading_id) -> Meter_Readings(reading_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`).
  - `fk_bills_tariff`: `Bills(tariff_id) -> Tariff_Plans(tariff_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`).
- **Downstream Reference:** `Payments(bill_id) -> Bills(bill_id)` (`fk_payments_bill`, `ON DELETE RESTRICT`, `ON UPDATE CASCADE`), preventing deletion of any bill that already has payments.

---

## 10. Constraints

- **Unique Constraints:** `uq_bills_number (bill_number)`, `uq_bills_reading (reading_id)`.
- **Check Constraints (MySQL 8.0.16+):**
  - `chk_bills_number_nonempty`: `CHAR_LENGTH(TRIM(bill_number)) > 0`
  - `chk_bills_due_date`: `due_date >= bill_date`
  - `chk_bills_units_nonneg`: `units_billed >= 0`
  - `chk_bills_energy_nonneg`: `energy_charges >= 0`
  - `chk_bills_fixed_nonneg`: `fixed_charges >= 0`
  - `chk_bills_tax_nonneg`: `tax_amount >= 0`
  - `chk_bills_total_nonneg`: `total_amount >= 0`
  - `chk_bills_status`: `bill_status IN ('Draft', 'Issued', 'Cancelled')`
- **Default Values:** `tax_amount DEFAULT 0.00`, `bill_status DEFAULT 'Issued'`.

---

## 11. Billing Calculation Formulas

$$\text{Units Consumed} = \text{current\_reading} - \text{previous\_reading}$$

$$\text{Energy Charges} = \text{units\_billed} \times \text{rate\_per\_unit}$$

$$\text{Fixed Charges} = \text{Tariff\_Plans.fixed\_charge}$$

$$\text{Tax Amount (5\% Electricity Duty)} = \operatorname{ROUND}(\text{energy\_charges} \times 0.05,\; 2)$$

$$\text{Total Amount} = \text{energy\_charges} + \text{fixed\_charges} + \text{tax\_amount}$$

---

## 12. Worked Numerical Example

Consider **`bill_id = 1`** (`BILL-202512-0001`), generated from **`reading_id = 9`** for Meter `DS-MTR-001` (Consumer `1`, **Aarav Kulkarni**, category `Domestic`):

1. **Reading Values (`Meter_Readings`, `reading_id = 9`):**
   - `reading_date = 2025-12-31`
   - `previous_reading = 1450.00` kWh, `current_reading = 1700.00` kWh
   - $\text{units\_consumed} = 1700.00 - 1450.00 = 250.00\text{ kWh}$
2. **Tariff Selection (`Tariff_Plans`):**
   - `consumer_type = 'Domestic'` and `2025-12-31` falls within `Tariff 2` (**Domestic Revised**, `effective_from = 2025-12-01`, `effective_to = 2026-12-31`).
   - `rate_per_unit = ₹6.00`, `fixed_charge = ₹100.00`.
3. **Charge Computation:**
   - $\text{energy\_charges} = 250.00 \times 6.00 = ₹1500.00$
   - $\text{fixed\_charges} = ₹100.00$
   - $\text{tax\_amount} = \operatorname{ROUND}(1500.00 \times 0.05,\; 2) = ₹75.00$
   - $\text{total\_amount} = 1500.00 + 100.00 + 75.00 = ₹1675.00$

---

## 13. Monthly Bill Generation Procedure

1. Identify unbilled rows in `Meter_Readings` (`LEFT JOIN Bills` / `NOT EXISTS`).
2. Resolve the meter's owning consumer via `Meter_Readings -> Meters -> Consumers` (`Meters.consumer_id = Consumers.consumer_id`).
3. Select the single eligible plan from `Tariff_Plans` where:
   - `eligible.consumer_type = c.consumer_type`
   - `eligible.effective_from <= r.reading_date`
   - `eligible.effective_to IS NULL OR eligible.effective_to >= r.reading_date`
   - Ordered by `eligible.effective_from DESC LIMIT 1`.
4. Copy `r.units_consumed` into `units_billed`, compute `energy_charges`, `fixed_charges`, and `tax_amount`, and insert into `Bills` (MySQL computes and stores `total_amount` automatically).
5. Demonstrated directly in `database/07_queries.sql` (Query 3.2).

---

## 14. Sample Billing Records

`database/05_sample_data.sql` (Section 3) inserts **15 bills** (`bill_id` 1..15) covering all 15 `Meter_Readings` across November 2025 (8 bills, `bill_date = 2025-12-01`) and December 2025 (7 bills, `bill_date = 2026-01-01`):

| `bill_id` | `bill_number` | `consumer_id` | `reading_id` | `tariff_id` | `units_billed` | `energy_charges` | `fixed_charges` | `tax_amount` | `total_amount` |
| ---: | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `BILL-202512-0001` | 1 | 9 | 2 | 250.00 | 1500.00 | 100.00 | 75.00 | 1675.00 |
| 2 | `BILL-202511-0002` | 2 | 2 | 3 | 600.00 | 4800.00 | 200.00 | 240.00 | 5240.00 |
| 3 | `BILL-202511-0003` | 4 | 3 | 1 | 170.00 | 935.00 | 90.00 | 46.75 | 1071.75 |
| 4 | `BILL-202511-0004` | 8 | 4 | 4 | 2350.00 | 22325.00 | 500.00 | 1116.25 | 23941.25 |
| 5 | `BILL-202511-0005` | 15 | 6 | 4 | 1700.00 | 16150.00 | 500.00 | 807.50 | 17457.50 |
| 6 | `BILL-202512-0006` | 8 | 12 | 4 | 2600.00 | 24700.00 | 500.00 | 1235.00 | 26435.00 |
| 7 | `BILL-202511-0007` | 12 | 5 | 3 | 360.00 | 2880.00 | 200.00 | 144.00 | 3224.00 |
| 8 | `BILL-202511-0008` | 1 | 1 | 1 | 220.00 | 1210.00 | 90.00 | 60.50 | 1360.50 |
| 9 | `BILL-202512-0009` | 15 | 14 | 4 | 1840.00 | 17480.00 | 500.00 | 874.00 | 18854.00 |
| 10 | `BILL-202512-0010` | 12 | 13 | 3 | 390.00 | 3120.00 | 200.00 | 156.00 | 3476.00 |
| 11 | `BILL-202512-0011` | 2 | 10 | 3 | 650.00 | 5200.00 | 200.00 | 260.00 | 5660.00 |
| 12 | `BILL-202512-0012` | 4 | 11 | 2 | 195.50 | 1173.00 | 100.00 | 58.65 | 1331.65 |
| 13 | `BILL-202511-0013` | 1 | 7 | 1 | 80.00 | 440.00 | 90.00 | 22.00 | 552.00 |
| 14 | `BILL-202511-0014` | 18 | 8 | 1 | 110.00 | 605.00 | 90.00 | 30.25 | 725.25 |
| 15 | `BILL-202512-0015` | 1 | 15 | 2 | 90.00 | 540.00 | 100.00 | 27.00 | 667.00 |

- **Totals across all 15 bills:** `11,605.50` kWh billed | `₹103,058.00` energy | `₹3,460.00` fixed | `₹5,152.90` tax | `₹111,670.90` total billed.
- **Integration Alignment:** `bill_id` 1..12 satisfy `total_amount >= cumulative payments` in Member 4's `Payments` sample data and Query 4.A, while `bill_id` 13..15 remain unpaid for Member 4's `vw_unpaid_bills` checks.

---

## 15. SQL Queries and Their Purpose

Implemented in `database/07_queries.sql` (Section 3, Queries `3.1`–`3.31`):
- **Basic Operations (`3.1`–`3.8`):** Display all bills, automated bill generation `INSERT` (from a temporary test reading), `UPDATE` (`Draft` -> `Issued`), safe `DELETE` of the isolated test bill, search by `bill_id` / `bill_number`, `WHERE` filtering, and `ORDER BY` sorting.
- **Billing Reports & Aggregates (`3.9`–`3.19`):** Consumer-specific bills, monthly bills, date-range bills, consumer-type summary, highest/lowest bills (`MAX()`/`MIN()`), consolidated `COUNT`/`SUM`/`AVG`/`MIN`/`MAX`, grouping by `bill_status`, month, and consumer, and `HAVING SUM(b.total_amount) > 5000.00`.
- **Joins (`3.20`–`3.25`):** `INNER JOIN` with `Meter_Readings` and `Tariff_Plans`, 4-table `JOIN` (`Bills`, `Meter_Readings`, `Meters`, `Consumers`), view-backed monthly billing report, `LEFT JOIN` to identify unbilled readings, and `RIGHT JOIN` / `UNION` demonstrations.
- **Nested Queries & Subqueries (`3.26`–`3.30`):** Above-average bills, consumers with above-average total billing, `IN` subquery on high-rate tariffs, and `EXISTS` / `NOT EXISTS` subqueries for billed vs. unbilled consumers.
- **Safe DDL (`3.31`):** `CREATE TEMPORARY TABLE`, `ALTER TABLE`, and `DROP TEMPORARY TABLE` on a temporary staging table.

---

## 16. Views

Implemented in `database/06_views.sql` (Section 3):
1. **`vw_monthly_bill_details`**: Joins `Bills`, `Meter_Readings`, `Meters`, `Consumers`, and `Tariff_Plans` to expose `bill_id`, `bill_number`, `consumer_id`, `consumer_name`, `consumer_type`, `meter_number`, `reading_id`, `reading_date`, `units_consumed`, `units_billed`, `tariff_id`, `tariff_name`, `rate_per_unit`, `energy_charges`, `fixed_charges`, `tax_amount`, `total_amount`, `bill_date`, `due_date`, and `bill_status`.
2. **`vw_area_billing_summary`**: Uses `LEFT JOIN` from `Areas` through `Consumers` to `Bills` to summarize `registered_consumers`, `total_bills`, `total_units_billed`, `total_energy_charges`, `total_fixed_charges`, `total_tax_amount`, `total_billed_amount`, and `average_bill_amount` per distribution area.

---

## 17. Integrity Testing

Implemented in `database/08_integrity_testing.sql` (`TC-3.01` through `TC-3.19`):
- **Positive Tests (executed inside `START TRANSACTION ... ROLLBACK` or read-only `SELECT`s):** `TC-3.01` (valid insert), `TC-3.15` (valid update), `TC-3.16` (valid isolated delete), `TC-3.17` (default `bill_status = 'Issued'`, `tax_amount = 0.00`, generated `total_amount`), `TC-3.18` (zero orphan foreign keys), and `TC-3.19` (zero duplicate readings, exact units, consumer ownership, tariff period, and charge math consistency).
- **Negative Tests (commented out with expected MySQL error codes):** `TC-3.02` (duplicate PK, Error `1062`), `TC-3.03` (duplicate `bill_number`, Error `1062`), `TC-3.04` (duplicate `reading_id`, Error `1062`), `TC-3.05`–`TC-3.07` (invalid `reading_id`, `tariff_id`, `consumer_id`, Error `1452`), `TC-3.08` (NULL required field, Error `1048`), `TC-3.09`–`TC-3.14` (negative units, energy charges, fixed charges, tax, invalid `bill_status`, and `due_date < bill_date`, Error `3819`).

---

## 18. Normalization

- **1NF:** All columns in `Bills` hold atomic scalar values; no repeating groups exist; `bill_id` is a non-null primary key.
- **2NF:** All candidate keys (`{bill_id}`, `{bill_number}`, `{reading_id}`) are single-attribute keys, making partial functional dependencies impossible.
- **3NF:** Consumer, reading, and tariff master details reside in `Consumers`, `Meter_Readings`, and `Tariff_Plans`, eliminating transitive dependencies on foreign keys.
- **BCNF:** Under the enforced key functional dependencies ($FD_{\text{B1}}, FD_{\text{B2}}, FD_{\text{B3}}$), every determinant is a candidate key (superkey), so `Bills` is in BCNF and requires **no further decomposition**. *(The stored generated column `total_amount` obeys the arithmetic expression `energy_charges + fixed_charges + tax_amount`, which MySQL protects from direct writes, eliminating update anomalies while supporting Member 4's triggers and views.)*
- **Lossless Join & Dependency Preservation:** Binary joins between `Bills` and `Consumers` (`consumer_id`), `Meter_Readings` (`reading_id`), and `Tariff_Plans` (`tariff_id`) all intersect on primary keys (superkeys of the parent tables), guaranteeing lossless joins. All key FDs are enforced locally on `Bills` via `PRIMARY KEY` and `UNIQUE` constraints without cross-table joins.

---

## 19. Functional Dependencies

Enforced key functional dependencies on `Bills`:
- $FD_{\text{B1}}: \text{bill\_id} \rightarrow \{\text{bill\_number}, \text{consumer\_id}, \text{reading\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$
- $FD_{\text{B2}}: \text{bill\_number} \rightarrow \{\text{bill\_id}, \text{consumer\_id}, \text{reading\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$
- $FD_{\text{B3}}: \text{reading\_id} \rightarrow \{\text{bill\_id}, \text{bill\_number}, \text{consumer\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$

**Candidate Keys:** `{bill_id}`, `{bill_number}`, `{reading_id}`  
**Prime Attributes:** `bill_id`, `bill_number`, `reading_id`  
**Non-Prime Attributes:** `consumer_id`, `tariff_id`, `bill_date`, `due_date`, `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, `total_amount`, `bill_status`

---

## 20. Conclusion

The Member 3 Monthly Bill Generation and Billing Management module (`Bills`) is complete, normalized to BCNF under its key functional dependencies, and fully integrated with Member 1's consumers/areas, Member 2's meters/tariffs/readings, and Member 4's payments and outstanding dues views without altering any other team member's deliverables.
