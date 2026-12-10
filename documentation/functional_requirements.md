# Functional Requirements

> **Instructions:** Document all database-level functional requirements for each module. Each requirement should map clearly to SQL tables, views, or queries in the `database/` folder. Do not include UI or frontend requirements.

## 1. Consumer & Area Management (Member 1)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-1.1 | **Area Registration & Management:** Store and retrieve distribution areas (`area_name`, `city`, `pincode`) while preventing duplicate `(area_name, city, pincode)` entries and protecting areas with assigned consumers from deletion. | `Areas` (`01_areas_consumers.sql`, `05_sample_data.sql`, `07_queries.sql` Q1) | High |
| FR-1.2 | **Consumer Registration:** Register new consumer accounts with mandatory personal/address details, unique phone number, optional unique email, connection date, valid `consumer_type`, and valid `area_id`. | `Consumers` (`01_areas_consumers.sql`, `05_sample_data.sql`, `07_queries.sql` Q3) | High |
| FR-1.3 | **Consumer Information Updates & Safe Deletion:** Update existing consumer details (such as `address` and `consumer_type`) and safely remove targeted records using unique/primary keys. | `Consumers` (`07_queries.sql` Q4–Q5) | High |
| FR-1.4 | **Consumer Search:** Look up consumers by `consumer_id` (primary key), `consumer_name` (partial `LIKE` match), or `phone_number` (unique key). | `Consumers` (`07_queries.sql` Q6–Q8) | High |
| FR-1.5 | **Area-Wise & City-Wise Consumer Listing:** Retrieve consumers belonging to a specific `area_id` or `city`, list joined area-consumer pairs (`INNER JOIN` / `LEFT JOIN`), and identify areas without any assigned consumers. | `Areas`, `Consumers` (`07_queries.sql` Q9, Q18–Q20, Q22, Q24) | Medium |
| FR-1.6 | **Consumer Categorization & Filtering:** Filter consumers by `consumer_type` (`Domestic`, `Commercial`, `Industrial`) or `connection_date`, and sort consumers alphabetically by name. | `Consumers` (`07_queries.sql` Q10–Q11, Q23), `consumer_details_view` (`06_views.sql`) | Medium |
| FR-1.7 | **Consumer Count & Distribution Reports:** Compute total registered consumers, area-wise consumer counts, category-wise consumer counts, areas exceeding a consumer threshold (`HAVING`), and areas with the maximum consumer count. | `Areas`, `Consumers` (`07_queries.sql` Q13–Q17, Q21) | Medium |
| FR-1.8 | **Consumer-Area Information Retrieval View:** Provide a unified virtual table (`consumer_details_view`) combining `Consumers` and `Areas` attributes for simplified querying by `city` or `consumer_type`. | `consumer_details_view` (`06_views.sql`) | Medium |

## 2. Meter, Tariff & Meter Reading Management (Member 2)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-2.1 | Maintain tariff plans, per-unit rates, fixed charges, and effective dates for Domestic, Commercial, and Industrial consumers. Update a selected plan's rate. | `Tariff_Plans` (`02_meters_tariffs_readings.sql`, `07_queries.sql` Section 2) | High |
| FR-2.2 | Register meters with unique meter numbers, link each meter to an existing consumer, and track its installation date, type, and status. | `Meters`, `Consumers` (`02_meters_tariffs_readings.sql`) | High |
| FR-2.3 | Record a monthly reading per meter and calculate consumption as the current reading minus the previous reading. | `Meter_Readings` (`02_meters_tariffs_readings.sql`, `07_queries.sql` Section 2) | High |
| FR-2.4 | Report monthly consumption and identify the highest-consuming consumers by total usage across their meters. Use `SUM`, `AVG`, `MAX`, `MIN`, `COUNT`, `GROUP BY`, and `HAVING` for consumption summaries and thresholds. | `vw_monthly_meter_consumption` (`06_views.sql`), `07_queries.sql` Section 2 | Medium |
| FR-2.5 | Retrieve meter, consumer, reading, and applicable tariff details for a reading date and consumer category. | `Meters`, `Consumers`, `Meter_Readings`, `Tariff_Plans` (`07_queries.sql` Section 2) | High |

## 3. Bill Generation & Billing Management (Member 3)

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-3.1 | **Monthly Bill Generation & Duplicate Prevention:** Generate electricity bills from unbilled `Meter_Readings` while verifying that the billed consumer matches the meter's assigned consumer (`Meters.consumer_id`) and enforcing a strict 1:1 reading-to-bill mapping (`uq_bills_reading`, `NOT EXISTS`). | `Bills`, `Meter_Readings`, `Meters`, `Consumers` (`03_bills.sql`, `05_sample_data.sql`, `07_queries.sql` Q3.2, Q3.24) | High |
| FR-3.2 | **Tariff Selection & Charge Calculation:** Select the valid tariff plan matching `Consumers.consumer_type` and `Meter_Readings.reading_date` within `[effective_from, effective_to]`, and compute `energy_charges = units_consumed * rate_per_unit`, `fixed_charges = fixed_charge`, `tax_amount`, and stored `total_amount = energy_charges + fixed_charges + tax_amount`. | `Bills`, `Tariff_Plans`, `Meter_Readings` (`03_bills.sql`, `07_queries.sql` Q3.2, Q3.20–Q3.21) | High |
| FR-3.3 | **Historical Invoice Snapshot & Lifecycle Management:** Preserve historical billed units and charges on each `Bills` row regardless of subsequent `Tariff_Plans` edits, support `bill_status` transitions (`Draft`, `Issued`, `Cancelled`), search by `bill_id` or `bill_number`, and allow safe deletion only for isolated bills without `Payments`. | `Bills` (`03_bills.sql`, `07_queries.sql` Q3.1, Q3.3–Q3.6) | High |
| FR-3.4 | **Consumer, Monthly, Date-Range & Status Reporting:** Retrieve bills filtered by `consumer_id`, billing month, `bill_date` range, `consumer_type`, `bill_status`, or `total_amount` thresholds, and identify highest/lowest/above-average bills and unbilled readings. | `Bills`, `Consumers`, `Meter_Readings` (`07_queries.sql` Q3.7–Q3.14, Q3.16, Q3.24–Q3.30) | Medium |
| FR-3.5 | **Billing Aggregations & Consolidated Views:** Summarize total units billed, itemized charges, bill counts, averages, min/max totals by month, consumer (`GROUP BY ... HAVING`), and distribution area via reusable views (`vw_monthly_bill_details`, `vw_area_billing_summary`). | `vw_monthly_bill_details`, `vw_area_billing_summary` (`06_views.sql`, `07_queries.sql` Q3.15, Q3.17–Q3.19, Q3.22–Q3.23) | Medium |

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
