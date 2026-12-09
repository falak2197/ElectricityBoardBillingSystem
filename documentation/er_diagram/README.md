# ER Diagram

> **Instructions:** Store the Entity-Relationship (ER) / Enhanced ER (EER) diagram files for the **Electricity Board (DISCOM) Billing System** in this directory.

## Recommended Files to Add

- `discom_er_diagram.mwb` — MySQL Workbench EER Model source file (optional if tracked by the team)
- `discom_er_diagram.png` or `discom_er_diagram.pdf` — Exported visual diagram for quick viewing on GitHub

## Entities to Include

1. `Areas`
2. `Consumers`
3. `Tariff_Plans`
4. `Meters`
5. `Meter_Readings`
6. `Bills`
7. `Payments`

## Checklist Before Committing

- [ ] All 7 entities and their primary keys are clearly labeled.
- [ ] All relationships and cardinalities (1:1, 1:N) are marked accurately.
- [ ] Diagram matches [../relational_schema.md](../relational_schema.md) and the SQL scripts in `../../database/`.

---

## Member 1 ER Model Contribution (`Areas` & `Consumers`)

### Entities, Attributes & Keys

1. **`Areas`** (Strong Entity)
   - **Primary Key:** `area_id` (surrogate key)
   - **Composite Alternate / Unique Key:** `{area_name, city, pincode}`
   - **Simple Attributes:** `area_name`, `city`, `pincode`
2. **`Consumers`** (Strong Entity)
   - **Primary Key:** `consumer_id` (surrogate key)
   - **Alternate / Unique Attributes:** `phone_number` (required, unique), `email` (optional, unique when non-null)
   - **Simple Attributes:** `consumer_name`, `address`, `connection_date`, `consumer_type`
   - **Foreign Key Attribute (relational mapping):** `area_id` → `Areas(area_id)`

### Relationship, Cardinality & Participation

- **Relationship:** `Areas` **SERVES** `Consumers` (equivalently `Consumers` **LOCATED_IN** `Areas`)
- **Cardinality Ratio:** **1 : N** (One distribution area serves zero, one, or many consumers; each consumer belongs to exactly one distribution area.)
- **Participation Constraints:**
  - **`Areas` → Partial (Optional) Participation (`0..N`):** A distribution area can be registered in `Areas` before any consumers are assigned to it (verified in `07_queries.sql` Query 24).
  - **`Consumers` → Total (Mandatory) Participation (`1..1`):** Every consumer must belong to an existing area (`area_id INT NOT NULL`, enforced by `fk_consumers_area` with `ON DELETE RESTRICT`).

```mermaid
erDiagram
    AREAS ||--o{ CONSUMERS : "serves (1:N)"
    AREAS {
        INT area_id PK
        VARCHAR area_name "UK (area_name, city, pincode)"
        VARCHAR city "UK (area_name, city, pincode)"
        VARCHAR pincode "UK (area_name, city, pincode)"
    }
    CONSUMERS {
        INT consumer_id PK
        VARCHAR consumer_name
        VARCHAR address
        VARCHAR phone_number UK
        VARCHAR email UK
        DATE connection_date
        VARCHAR consumer_type
        INT area_id FK
    }
```
