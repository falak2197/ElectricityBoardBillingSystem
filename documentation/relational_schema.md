# Relational Schema

> **Instructions:** Document the relational schema derived from the ER diagram. List each relation in standard relational notation (underline Primary Keys, mark Foreign Keys) and summarize all relationships and cardinalities. Update this file whenever table definitions in `database/` change.

## 1. Relation Notations

<!-- Replace placeholder attributes with the exact finalized column names from 01–04 SQL scripts. -->

1. **Areas** (<u>`area_id`</u> [PK], `area_name`, `city`, `pincode`)  
   *(Composite Unique Key: `uq_areas_location (area_name, city, pincode)`)*
2. **Consumers** (<u>`consumer_id`</u> [PK], `consumer_name`, `address`, `phone_number` [UNIQUE], `email` [UNIQUE, NULL], `connection_date`, `consumer_type`, `area_id` [FK -> `Areas.area_id`])
3. **Tariff_Plans** (`tariff_id` [PK], ...)
4. **Meters** (`meter_id` [PK], ..., `consumer_id` [FK -> Consumers.consumer_id], `tariff_id` [FK -> Tariff_Plans.tariff_id])
5. **Meter_Readings** (`reading_id` [PK], ..., `meter_id` [FK -> Meters.meter_id])
6. **Bills** (`bill_id` [PK], ..., `consumer_id` [FK -> Consumers.consumer_id], `reading_id` [FK -> Meter_Readings.reading_id], `tariff_id` [FK -> Tariff_Plans.tariff_id])
7. **Payments** (`payment_id` [PK], ..., `bill_id` [FK -> Bills.bill_id])

## 2. Relationship & Cardinality Mapping

| Relationship | Entity A | Cardinality | Entity B | Mapping Strategy |
| :--- | :--- | :--- | :--- | :--- |
| Located In | `Areas` | _1 : N_ | `Consumers` | Foreign key in `Consumers` |
| Assigned To | `Consumers` | _1 : N_ | `Meters` | Foreign key in `Meters` |
| Governed By | `Tariff_Plans` | _1 : N_ | `Meters` | Foreign key in `Meters` |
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

*(Members 2, 3, and 4 referential integrity summaries to be added.)*
