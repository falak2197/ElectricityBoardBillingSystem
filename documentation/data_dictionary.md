# Data Dictionary

> **Instructions:** Maintain a complete attribute-level reference for all 7 tables in `discom_billing_system`. For each table, document every column's MySQL data type, nullability, key type, constraints/defaults, and description. Keep this synchronized with `database/01_*.sql` through `database/04_*.sql`.

---

## 1. `Areas` (Member 1)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `area_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique area identifier_ |
| _column_2_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 2. `Consumers` (Member 1)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `consumer_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique consumer identifier_ |
| `area_id` | _e.g., INT_ | NO | FK | `REFERENCES Areas(area_id)` | _Assigned distribution area_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 3. `Tariff_Plans` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `tariff_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique tariff plan identifier_ |
| _column_2_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 4. `Meters` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `meter_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique meter identifier_ |
| `consumer_id` | _e.g., INT_ | NO | FK | `REFERENCES Consumers(consumer_id)` | _Consumer owning the meter_ |
| `tariff_id` | _e.g., INT_ | NO | FK | `REFERENCES Tariff_Plans(tariff_id)` | _Applicable tariff plan_ |
| _column_4_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 5. `Meter_Readings` (Member 2)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `reading_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique reading identifier_ |
| `meter_id` | _e.g., INT_ | NO | FK | `REFERENCES Meters(meter_id)` | _Meter being read_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 6. `Bills` (Member 3)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `bill_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique bill identifier_ |
| `reading_id` | _e.g., INT_ | NO | FK | `REFERENCES Meter_Readings(reading_id)` | _Source meter reading_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |

## 7. `Payments` (Member 4)

| Column Name | Data Type | Nullable | Key | Constraints / Default | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `payment_id` | _e.g., INT_ | NO | PK | _AUTO_INCREMENT_ | _Unique payment identifier_ |
| `bill_id` | _e.g., INT_ | NO | FK | `REFERENCES Bills(bill_id)` | _Bill being paid_ |
| _column_3_ | _TBD_ | _TBD_ | _-_ | _TBD_ | _Add description_ |
