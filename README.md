# Electricity Board (DISCOM) Billing System

**Project Status:** In Development

## Project Description

The **Electricity Board (DISCOM) Billing System** is a relational Database Management System (DBMS) academic project designed and implemented using **MySQL** and **MySQL Workbench**. The system models and manages core distribution company (DISCOM) operations, including distribution areas, electricity consumers, installed meters, tariff plans, monthly meter readings, electricity bills, payments, and outstanding dues.

This repository provides a structured, collaborative workspace for a 4-member team to design, normalize, implement, and test the database schema strictly using MySQL SQL scripts.

---

## Problem Statement

Electricity distribution companies manage large volumes of consumer accounts, meter installations, periodic readings, slab-based tariff plans, billing cycles, and payment transactions. Manual or unnormalized record-keeping leads to data redundancy, inconsistent billing calculations, difficulty tracking unpaid bills and outstanding dues, and poor auditability. A well-structured, normalized relational database is required to maintain data integrity, enforce business rules, and support accurate billing and reporting queries.

---

## Project Objectives

- Design an Entity-Relationship (ER) model for an electricity distribution billing system.
- Convert the ER model into a normalized relational schema (up to 3NF / BCNF) with lossless join and dependency preservation.
- Implement the database schema in MySQL using primary keys, foreign keys, unique constraints, check constraints, and indexes.
- Populate realistic sample records and develop SQL views and analytical queries for billing, consumption, payments, and dues reporting.
- Validate data integrity and business rules through structured SQL test cases.

---

## Key Features

- **Distribution Area & Consumer Management:** Organize consumers by distribution areas, connection types, and account status.
- **Meter & Tariff Management:** Track electricity meters assigned to consumers and maintain category/slab-based tariff plans.
- **Monthly Meter Reading Tracking:** Record periodic meter readings and compute units consumed per billing cycle.
- **Bill Generation:** Generate monthly electricity bills from meter readings and applicable tariff rates.
- **Payment & Outstanding Dues Tracking:** Record full/partial payments against bills and calculate remaining dues and overdue balances.
- **Reporting Views & Queries:** Predefined SQL views and queries for area-wise summaries, billing totals, revenue collection, and unpaid bills.

---

## Technologies Used

- **Database Management System:** MySQL
- **Database Design & Client Tool:** MySQL Workbench

> **Note:** This is strictly a DBMS academic project implemented using MySQL SQL scripts only (no frontend or backend application code).

---

## Repository & Database Structure Overview

```text
ElectricityBoardBillingSystem/
├── .gitignore
├── README.md
├── database/
│   ├── 00_create_database.sql
│   ├── 01_areas_consumers.sql
│   ├── 02_meters_tariffs_readings.sql
│   ├── 03_bills.sql
│   ├── 04_payments.sql
│   ├── 05_sample_data.sql
│   ├── 06_views.sql
│   ├── 07_queries.sql
│   └── 08_integrity_testing.sql
├── documentation/
│   ├── project_overview.md
│   ├── functional_requirements.md
│   ├── business_rules.md
│   ├── relational_schema.md
│   ├── data_dictionary.md
│   ├── normalization.md
│   └── er_diagram/
│       └── README.md
├── screenshots/
│   └── README.md
└── team/
    └── task_division.md
```

### Core Database Tables (`discom_billing_system`)

| File | Tables | Responsible Owner |
| :--- | :--- | :--- |
| `01_areas_consumers.sql` | `Areas`, `Consumers` | Member 1 |
| `02_meters_tariffs_readings.sql` | `Meters`, `Tariff_Plans`, `Meter_Readings` | Member 2 |
| `03_bills.sql` | `Bills` | Member 3 |
| `04_payments.sql` | `Payments` | Member 4 |

---

## Team Members & Responsibilities

- **Member 1 — Consumer & Area Management** (`Areas`, `Consumers`, consumer CRUD queries, area-wise consumer reports)
- **Member 2 — Meter, Tariff & Meter Reading Management** (`Meters`, `Tariff_Plans`, `Meter_Readings`, consumption calculations)
- **Member 3 — Bill Generation & Billing Management** (`Bills`, bill generation logic, electricity charge calculations, monthly billing reports)
- **Member 4 — Payment Management & Outstanding Dues** (`Payments`, payment recording, outstanding dues calculations, revenue and unpaid bill reports)

For a detailed breakdown of individual and shared deliverables, see [team/task_division.md](team/task_division.md).

---

## Setup & Execution Instructions (MySQL Workbench)

### Prerequisites

1. Install **MySQL Server** (MySQL 8.0 or later recommended).
2. Install **MySQL Workbench**.
3. Clone this repository to your local machine:
   ```bash
   git clone <repository-url>
   cd ElectricityBoardBillingSystem
   ```

### Running the SQL Scripts in Order

Open **MySQL Workbench**, connect to your local MySQL instance, and open/execute each SQL script via **File → Open SQL Script...** (or `Ctrl+Shift+O`), then click the **Execute** (lightning bolt) icon in the exact order below:

1. `database/00_create_database.sql` — Creates and selects the `discom_billing_system` database.
2. `database/01_areas_consumers.sql` — Creates `Areas` and `Consumers` tables.
3. `database/02_meters_tariffs_readings.sql` — Creates `Meters`, `Tariff_Plans`, and `Meter_Readings` tables.
4. `database/03_bills.sql` — Creates the `Bills` table.
5. `database/04_payments.sql` — Creates the `Payments` table.
6. `database/05_sample_data.sql` — Inserts sample records in dependency order.
7. `database/06_views.sql` — Creates reusable SQL views.
8. `database/07_queries.sql` — Runs analytical, operational, and reporting queries.
9. `database/08_integrity_testing.sql` — Executes constraint and data integrity test cases.

### Git Collaboration Guidelines

- Follow the numbered SQL file naming convention (`00_...` through `08_...`) so table dependencies are always respected.
- Work in your assigned module sections and use clear SQL comments (`-- Member X: ...`) when adding queries to shared files (`05_sample_data.sql` through `08_integrity_testing.sql`).
- Pull the latest changes before starting new work and test scripts sequentially from `00` to `08` before committing.
