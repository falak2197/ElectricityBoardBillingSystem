# Functional Requirements

> **Instructions:** Document all database-level functional requirements for each module. Each requirement should map clearly to SQL tables, views, or queries in the `database/` folder. Do not include UI or frontend requirements.

## 1. Consumer & Area Management (Member 1)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-1.1 | _e.g., Register and manage distribution areas_ | `Areas` | _High/Medium_ |
| FR-1.2 | _e.g., Add, update, and deactivate consumer accounts_ | `Consumers` | _High/Medium_ |
| FR-1.3 | _e.g., Generate area-wise consumer reports_ | `07_queries.sql` | _Medium_ |

## 2. Meter, Tariff & Meter Reading Management (Member 2)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-2.1 | _e.g., Maintain tariff plans by consumer category_ | `Tariff_Plans` | _High/Medium_ |
| FR-2.2 | _e.g., Assign electricity meters to consumers_ | `Meters` | _High/Medium_ |
| FR-2.3 | _e.g., Record monthly meter readings and compute consumption_ | `Meter_Readings` | _High/Medium_ |

## 3. Bill Generation & Billing Management (Member 3)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-3.1 | _e.g., Generate monthly electricity bills from meter readings_ | `Bills` | _High/Medium_ |
| FR-3.2 | _e.g., Calculate energy charges, fixed charges, and total payable_ | `Bills`, `Tariff_Plans` | _High/Medium_ |
| FR-3.3 | _e.g., Produce monthly billing summary reports_ | `06_views.sql`, `07_queries.sql` | _Medium_ |

## 4. Payment Management & Outstanding Dues (Member 4)

| Req ID | Requirement Description | Related Tables / Views / Queries | Expected Outcome | Priority |
| :--- | :--- | :--- | :--- | :--- |
| FR-4.1 | Record successful bill payment transactions with `bill_id`, `payment_date`, `amount_paid`, `payment_mode`, and unique `transaction_ref`. | `Payments` (`04_payments.sql`), `07_queries.sql` (Query 4.A) | Payment row is stored with auto-incremented `payment_id`, valid FK, positive amount, and allowed mode; invalid data is rejected. | High |
| FR-4.2 | Enforce payment mode validation (`UPI`, `Cash`, `Card`, `Net Banking`), positive amounts, and unique transaction references. | `Payments` CHECK & UNIQUE constraints (`04_payments.sql`), `08_integrity_testing.sql` (`TC-4.01`–`TC-4.08`) | Database rejects duplicate references, zero/negative amounts, NULL mandatory fields, and unsupported payment modes. | High |
| FR-4.3 | Support single full payments, partial payments, and multiple installments per bill while preventing cumulative overpayments. | `Payments` triggers (`04_payments.sql`), `05_sample_data.sql`, `08_integrity_testing.sql` (`TC-4.09`) | Multiple valid installments accumulate toward a bill; any insert/update causing `SUM(amount_paid) > total_amount` is blocked. | High |
| FR-4.4 | Compute per-bill outstanding dues and derived bill settlement status (`Fully Paid`, `Partially Paid`, `Unpaid`, or `Overpaid (Invalid)`). | `vw_outstanding_dues` (`06_views.sql`), `07_queries.sql` (Queries 4.E–4.H) | Accurate remaining balance returned for every bill using `COALESCE()`, without storing redundant dues columns. | High |
| FR-4.5 | Identify and list completely unpaid bills (`vw_unpaid_bills`) and include unpaid bills in `LEFT JOIN` reports. | `vw_unpaid_bills` (`06_views.sql`), `07_queries.sql` (Queries 4.F, 4.R) | Bills with zero successful payments appear with `0.00` paid and full `total_amount` due. | High |
| FR-4.6 | Retrieve payment history by bill and by consumer. | `vw_payment_details` (`06_views.sql`), `07_queries.sql` (Queries 4.B, 4.C, 4.Q) | Chronological list of payment transactions for a requested `bill_id` or `consumer_id`. | Medium |
| FR-4.7 | Generate revenue analytics (`SUM`, `MAX`, `AVG`, `COUNT`, monthly `GROUP BY`, payment-mode `GROUP BY ... HAVING`) and DISCOM/consumer-wise outstanding dues reports. | `07_queries.sql` (Queries 4.D, 4.I–4.P, 4.S) | Accurate aggregate revenue, monthly collection trends, consumer summaries, and top debtor lists without join fan-out. | Medium |
| FR-4.8 | Support controlled corrections/removals of erroneous payment entries and verify dues reconciliation integrity. | `07_queries.sql` (Queries 4.T–4.V), `08_integrity_testing.sql` (`TC-4.10`) | Safe targeted updates/deletes using unique keys and zero reconciliation discrepancies across views and base tables. | Medium |

## 5. Non-Functional / Data Integrity Requirements (Shared)

<!-- Document constraints, indexing expectations, and audit/integrity requirements. -->

- _Add data integrity, constraint, and consistency requirements._
