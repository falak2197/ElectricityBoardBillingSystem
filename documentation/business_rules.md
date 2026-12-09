# Business Rules

> **Instructions:** List every domain rule and database constraint that governs how data is inserted, calculated, and validated in `discom_billing_system`. Each rule should correspond to MySQL constraints (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `NOT NULL`) or query logic.

## 1. Area & Consumer Rules (Member 1)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-1.1 | _e.g., Every consumer must belong to a valid distribution area._ | `FOREIGN KEY (area_id)` |
| BR-1.2 | _e.g., Consumer number must be unique across the DISCOM._ | `UNIQUE` constraint |

## 2. Meter, Tariff & Meter Reading Rules (Member 2)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-2.1 | _e.g., Meter serial number must be unique._ | `UNIQUE` constraint |
| BR-2.2 | _e.g., Current reading must be greater than or equal to previous reading._ | `CHECK` constraint |
| BR-2.3 | _e.g., Only one reading per meter per billing month/year._ | Composite `UNIQUE` constraint |

## 3. Billing Rules (Member 3)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-3.1 | _e.g., A bill must reference a valid meter reading._ | `FOREIGN KEY` + `UNIQUE` |
| BR-3.2 | _e.g., Due date cannot precede the bill date._ | `CHECK (due_date >= bill_date)` |
| BR-3.3 | _e.g., Total bill amount must be non-negative._ | `CHECK` constraint |

## 4. Payment & Outstanding Dues Rules (Member 4)

| Rule ID | Business Rule | Enforcement Mechanism in MySQL |
| :--- | :--- | :--- |
| BR-4.1 | _e.g., Payment amount must be strictly positive._ | `CHECK (amount_paid > 0)` |
| BR-4.2 | _e.g., Outstanding dues equal bill total minus sum of successful payments._ | View / Query calculation |
| BR-4.3 | _e.g., Define allowed payment modes and statuses._ | `ENUM` or `CHECK` constraint |

## 5. Deletion & Update Policies

<!-- Specify ON DELETE / ON UPDATE behavior (RESTRICT, CASCADE, SET NULL) across all foreign keys and explain why. -->

| Parent Table | Child Table | Foreign Key | ON DELETE | ON UPDATE | Rationale |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Areas` | `Consumers` | `area_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Consumers` | `Meters` | `consumer_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Tariff_Plans` | `Meters` | `tariff_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Meters` | `Meter_Readings` | `meter_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Meter_Readings` | `Bills` | `reading_id` | _TBD_ | _TBD_ | _Explain rule_ |
| `Bills` | `Payments` | `bill_id` | _TBD_ | _TBD_ | _Explain rule_ |
