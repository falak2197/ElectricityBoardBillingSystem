# Relational Schema

> **Instructions:** Document the relational schema derived from the ER diagram. List each relation in standard relational notation (underline Primary Keys, mark Foreign Keys) and summarize all relationships and cardinalities. Update this file whenever table definitions in `database/` change.

## 1. Relation Notations

<!-- Replace placeholder attributes with the exact finalized column names from 01–04 SQL scripts. -->

1. **Areas** (`area_id` [PK], ...)
2. **Consumers** (`consumer_id` [PK], ..., `area_id` [FK -> Areas.area_id])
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

_To be added._
