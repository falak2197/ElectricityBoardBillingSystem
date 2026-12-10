# Relational Schema

> **Instructions:** Document the relational schema derived from the ER diagram. List each relation in standard relational notation (underline Primary Keys, mark Foreign Keys) and summarize all relationships and cardinalities. Update this file whenever table definitions in `database/` change.

## 1. Relation Notations

<!-- Replace placeholder attributes with the exact finalized column names from 01–04 SQL scripts. -->

1. **Areas** (<u>`area_id`</u> [PK], `area_name`, `city`, `pincode`)  
   *(Composite Unique Key: `uq_areas_location (area_name, city, pincode)`)*
2. **Consumers** (<u>`consumer_id`</u> [PK], `consumer_name`, `address`, `phone_number` [UNIQUE], `email` [UNIQUE, NULL], `connection_date`, `consumer_type`, `area_id` [FK -> `Areas.area_id`])
3. **Tariff_Plans** (<u>`tariff_id`</u> [PK], `tariff_name`, `consumer_type`, `rate_per_unit`, `fixed_charge`, `effective_from`, `effective_to`)
4. **Meters** (<u>`meter_id`</u> [PK], `meter_number` [UNIQUE], `consumer_id` [FK -> `Consumers.consumer_id`], `installation_date`, `meter_type`, `meter_status`)
5. **Meter_Readings** (<u>`reading_id`</u> [PK], `meter_id` [FK -> `Meters.meter_id`], `reading_date`, `previous_reading`, `current_reading`, `units_consumed` [GENERATED])
6. **Bills** (<u>`bill_id`</u> [PK], `bill_number` [UNIQUE], `consumer_id` [FK -> `Consumers.consumer_id`], `reading_id` [FK -> `Meter_Readings.reading_id`, UNIQUE], `tariff_id` [FK -> `Tariff_Plans.tariff_id`], `bill_date`, `due_date`, `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, `total_amount` [GENERATED], `bill_status`)
7. **Payments** (`payment_id` [PK], ..., `bill_id` [FK -> Bills.bill_id])

## 2. Relationship & Cardinality Mapping

| Relationship | Entity A | Cardinality | Entity B | Mapping Strategy |
| :--- | :--- | :--- | :--- | :--- |
| Located In | `Areas` | _1 : N_ | `Consumers` | Foreign key in `Consumers` |
| Assigned To | `Consumers` | _1 : N_ | `Meters` | Foreign key in `Meters` |
| Records | `Meters` | _1 : N_ | `Meter_Readings` | Foreign key in `Meter_Readings` |
| Generates | `Meter_Readings` | _1 : 1_ | `Bills` | Unique foreign key in `Bills` |
| Settled By | `Bills` | _1 : N_ | `Payments` | Foreign key in `Payments` |

## 3. Referential Integrity Summary

<!-- Document any composite keys, unique constraints, or derived attributes (if stored vs. computed). -->

### Member 1 (`Areas` & `Consumers`)
- **Primary Keys:** `Areas.area_id` (`INT AUTO_INCREMENT`) and `Consumers.consumer_id` (`INT AUTO_INCREMENT`).
- **Foreign Key:** `Consumers.area_id` references `Areas.area_id` with `ON DELETE RESTRICT ON UPDATE CASCADE` (`fk_consumers_area`), enforcing total participation on `Consumers` and preventing deletion of any `Areas` row while consumers are assigned to it.
- **Unique Constraints:**
  - `Areas`: composite `UNIQUE (area_name, city, pincode)` (`uq_areas_location`).
  - `Consumers`: `UNIQUE (phone_number)` (`uq_consumers_phone`) and `UNIQUE (email)` (`uq_consumers_email`, allowing multiple `NULL` values).
- **Domain / Check Constraints:** Non-empty trimmed strings on `area_name`, `city`, `consumer_name`, and `address`; 5–10 digit `pincode` regex; phone format regex; basic email format when non-null; `consumer_type IN ('Domestic', 'Commercial', 'Industrial')`.
- **Derived Attributes:** None stored in `Areas` or `Consumers` (area-wise consumer counts are computed dynamically via `GROUP BY` queries in `07_queries.sql`).

### Member 2 (`Meters`, `Tariff_Plans` & `Meter_Readings`)

- The primary keys are `meter_id`, `tariff_id`, and `reading_id`. Each is a signed `INT AUTO_INCREMENT`.
- `Meters.consumer_id` references `Consumers.consumer_id` and `Meter_Readings.meter_id` references `Meters.meter_id`. Both foreign keys use `ON DELETE RESTRICT ON UPDATE CASCADE`.
- `Meters.meter_number` and `Tariff_Plans (consumer_type, effective_from)` are unique. The unique functional index on `meter_id` and `EXTRACT(YEAR_MONTH FROM reading_date)` limits each meter to one reading per month.
- `units_consumed` is generated from the two cumulative readings. Tariff lookup matches the consumer category and the reading date against the plan's effective period.

### Member 3 (`Bills`)

- **Primary Key:** `Bills.bill_id` (`INT NOT NULL AUTO_INCREMENT`, `pk_bills`), referenced by `Payments.bill_id`.
- **Foreign Keys:**
  - `Bills.consumer_id` references `Consumers(consumer_id)` (`fk_bills_consumer`).
  - `Bills.reading_id` references `Meter_Readings(reading_id)` (`fk_bills_reading`).
  - `Bills.tariff_id` references `Tariff_Plans(tariff_id)` (`fk_bills_tariff`).
  - All three foreign keys enforce `ON DELETE RESTRICT ON UPDATE CASCADE` to preserve billing history and audit trails.
- **Unique Constraints:** `UNIQUE (bill_number)` (`uq_bills_number`) and `UNIQUE (reading_id)` (`uq_bills_reading`, enforcing the 1:1 reading-to-bill relationship).
- **Domain / Check Constraints:** Non-blank `bill_number`, `due_date >= bill_date`, non-negative `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, and `total_amount`, and `bill_status IN ('Draft', 'Issued', 'Cancelled')` (default `'Issued'`).
- **Derived / Snapshot Attributes:** `total_amount` is a MySQL `STORED` generated column (`energy_charges + fixed_charges + tax_amount`). `units_billed`, `energy_charges`, and `fixed_charges` are stored as historical invoice snapshots so future tariff changes never alter issued bills.

*(Member 4 referential integrity summary to be added.)*
