# Team Task Division

**Project:** Electricity Board (DISCOM) Billing System  
**Team Size:** 4 Members  
**Database:** `discom_billing_system` (MySQL & MySQL Workbench)

---

## Individual Module Responsibilities

### Member 1 — Consumer & Area Management
- **Schema Design & Implementation (`database/01_areas_consumers.sql`):**
  - `Areas` table
  - `Consumers` table
- **Sample Data, Views & Queries (`05_sample_data.sql`, `06_views.sql`, `07_queries.sql`):**
  - Consumer CRUD queries (`INSERT`, `SELECT`, `UPDATE`, `DELETE`)
  - Area-wise consumer reports
- **Documentation:**
  - `Areas` and `Consumers` entries in `data_dictionary.md`, `business_rules.md`, and `functional_requirements.md`

---

### Member 2 — Meter, Tariff & Meter Reading Management
- **Schema Design & Implementation (`database/02_meters_tariffs_readings.sql`):**
  - `Meters` table
  - `Tariff_Plans` table
  - `Meter_Readings` table
- **Sample Data, Views & Queries (`05_sample_data.sql`, `06_views.sql`, `07_queries.sql`):**
  - Consumption calculations (units consumed per billing cycle)
  - Meter assignment and tariff plan lookup queries
- **Documentation:**
  - `Meters`, `Tariff_Plans`, and `Meter_Readings` entries in `data_dictionary.md`, `business_rules.md`, and `functional_requirements.md`

---

### Member 3 — Bill Generation & Billing Management
- **Schema Design & Implementation (`database/03_bills.sql`):**
  - `Bills` table
- **Sample Data, Views & Queries (`05_sample_data.sql`, `06_views.sql`, `07_queries.sql`):**
  - Bill generation logic
  - Electricity charge calculations (energy charges, fixed charges, taxes/surcharges, total bill amount)
  - Monthly billing reports
- **Documentation:**
  - `Bills` entries in `data_dictionary.md`, `business_rules.md`, and `functional_requirements.md`

---

### Member 4 — Payment Management & Outstanding Dues
- **Schema Design & Implementation (`database/04_payments.sql`):**
  - `Payments` table
- **Sample Data, Views & Queries (`05_sample_data.sql`, `06_views.sql`, `07_queries.sql`):**
  - Payment recording
  - Outstanding dues calculations
  - Revenue and unpaid bill reports
- **Documentation:**
  - `Payments` entries in `data_dictionary.md`, `business_rules.md`, and `functional_requirements.md`

---

## Shared Responsibilities (All 4 Members)

All team members collaborate on the core DBMS design, verification, and academic deliverables:

- **ER Diagram** (`documentation/er_diagram/`)
- **Relational Schema** (`documentation/relational_schema.md`)
- **Normalization (1NF, 2NF, 3NF, BCNF)** (`documentation/normalization.md`)
- **Functional Dependencies** (`documentation/normalization.md`)
- **Lossless Join and Dependency Preservation** (`documentation/normalization.md`)
- **Data Integrity Testing** (`database/08_integrity_testing.sql`)
- **Final Documentation** (`README.md`, `documentation/`, `screenshots/`)

---

## Collaboration Workflow

1. Agree on table keys (`PK` / `FK`) and column naming conventions before editing `01_` through `04_` SQL files.
2. Add your SQL statements only inside your designated sections in shared scripts (`05_` through `08_`).
3. Test the full sequence `00` → `08` in MySQL Workbench before pushing changes to GitHub.
4. Keep documentation in `documentation/` synchronized with the latest SQL scripts.
