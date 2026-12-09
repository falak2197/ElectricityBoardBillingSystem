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

| Req ID | Requirement Description | Related Tables / Queries | Priority |
| :--- | :--- | :--- | :--- |
| FR-4.1 | _e.g., Record bill payment transactions_ | `Payments` | _High/Medium_ |
| FR-4.2 | _e.g., Calculate outstanding dues for partial or unpaid bills_ | `Bills`, `Payments` | _High/Medium_ |
| FR-4.3 | _e.g., Report total revenue and unpaid/overdue bills_ | `06_views.sql`, `07_queries.sql` | _Medium_ |

## 5. Non-Functional / Data Integrity Requirements (Shared)

<!-- Document constraints, indexing expectations, and audit/integrity requirements. -->

- _Add data integrity, constraint, and consistency requirements._
