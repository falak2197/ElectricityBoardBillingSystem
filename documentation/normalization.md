# Normalization & Dependency Analysis

> **Instructions:** Complete this document jointly as a team after finalizing the relational schema. Record all functional dependencies, verify normalization stages (1NF, 2NF, 3NF, BCNF), and prove lossless join and dependency preservation for any decomposed relations. Do not record unverified results.

## 1. Functional Dependencies (FDs)

<!-- List the non-trivial functional dependencies for each table once attributes are finalized. -->

| Table | Candidate Key(s) | Functional Dependencies (X -> Y) |
| :--- | :--- | :--- |
| `Areas` | `{area_id}`, `{area_name, city, pincode}` | `area_id -> {area_name, city, pincode}`; `{area_name, city, pincode} -> area_id` |
| `Consumers` | `{consumer_id}`, `{phone_number}` *(plus non-null `{email}`)* | `consumer_id -> {consumer_name, address, phone_number, email, connection_date, consumer_type, area_id}`; `phone_number -> {consumer_id, consumer_name, address, email, connection_date, consumer_type, area_id}` *(and for non-null values, `email -> {consumer_id, ...}`)* |
| `Tariff_Plans` | _TBD_ | _e.g., tariff_id -> ..._ |
| `Meters` | _TBD_ | _e.g., meter_id -> ..._ |
| `Meter_Readings` | _TBD_ | _e.g., reading_id -> ..._ |
| `Bills` | `{bill_id}`, `{bill_number}`, `{reading_id}` | `bill_id -> {bill_number, consumer_id, reading_id, tariff_id, bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, total_amount, bill_status}`; `bill_number -> {bill_id, ...}`; `reading_id -> {bill_id, ...}` *(plus generated expression `{energy_charges, fixed_charges, tax_amount} -> total_amount`)* |
| `Payments` | _TBD_ | _e.g., payment_id -> ..._ |

#### Member 1 Key, Closure & Prime Attribute Analysis (`Areas` & `Consumers`)

1. **`Areas(area_id, area_name, city, pincode)`**
   - **Enforced FDs (from `PRIMARY KEY` & `UNIQUE`):**
     - $FD_1: \text{area\_id} \rightarrow \{\text{area\_name}, \text{city}, \text{pincode}\}$
     - $FD_2: \{\text{area\_name}, \text{city}, \text{pincode}\} \rightarrow \text{area\_id}$
   - **Domain Assumption Note (Not Schema-Enforced):** In real-world postal systems, a `pincode` often maps to one `city` ($\text{pincode} \rightarrow \text{city}$). Because municipal/postal boundaries can overlap and the SQL schema intentionally omits a separate `Pincodes` lookup table, $\text{pincode} \rightarrow \text{city}$ is **not** enforced as a database FD.
   - **Attribute Closures:**
     - $\{\text{area\_id}\}^+ = \{\text{area\_id}, \text{area\_name}, \text{city}, \text{pincode}\}$
     - $\{\text{area\_name}, \text{city}, \text{pincode}\}^+ = \{\text{area\_id}, \text{area\_name}, \text{city}, \text{pincode}\}$
     - Proper subsets (e.g., $\{\text{area\_name}\}^+ = \{\text{area\_name}\}$, $\{\text{city}\}^+ = \{\text{city}\}$, $\{\text{area\_name}, \text{city}\}^+ = \{\text{area\_name}, \text{city}\}$) do not determine all attributes under $\{FD_1, FD_2\}$.
   - **Candidate Keys:** $\{\text{area\_id}\}$ and $\{\text{area\_name}, \text{city}, \text{pincode}\}$.
   - **Superkeys:** Any superset of a candidate key, e.g., $\{\text{area\_id}\}$, $\{\text{area\_id}, \text{city}\}$, $\{\text{area\_name}, \text{city}, \text{pincode}\}$, $\{\text{area\_id}, \text{area\_name}, \text{city}, \text{pincode}\}$.
   - **Prime Attributes:** `area_id`, `area_name`, `city`, `pincode` (every attribute belongs to at least one candidate key).
   - **Non-Prime Attributes:** None ($\emptyset$).

2. **`Consumers(consumer_id, consumer_name, address, phone_number, email, connection_date, consumer_type, area_id)`**
   - **Enforced FDs (from `PRIMARY KEY` & `UNIQUE`):**
     - $FD_3: \text{consumer\_id} \rightarrow \{\text{consumer\_name}, \text{address}, \text{phone\_number}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id}\}$
     - $FD_4: \text{phone\_number} \rightarrow \{\text{consumer\_id}, \text{consumer\_name}, \text{address}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id}\}$
     - *SQL `NULL` Semantics Note on `email`:* `uq_consumers_email` enforces uniqueness on all non-null `email` values while allowing multiple `NULL`s (`email` is optional). Therefore, `email` acts as an alternate unique identifier only over non-null rows; strictly non-null candidate keys are $\{\text{consumer\_id}\}$ and $\{\text{phone\_number}\}$.
   - **Attribute Closures:**
     - $\{\text{consumer\_id}\}^+ = \{\text{consumer\_id}, \text{consumer\_name}, \text{address}, \text{phone\_number}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id}\}$
     - $\{\text{phone\_number}\}^+ = \{\text{consumer\_id}, \text{consumer\_name}, \text{address}, \text{phone\_number}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id}\}$
     - Non-key attributes determine only themselves, e.g., $\{\text{area\_id}\}^+ = \{\text{area\_id}\}$ within `Consumers` (`area_name`, `city`, `pincode` are stored in `Areas`).
   - **Candidate Keys:** $\{\text{consumer\_id}\}$, $\{\text{phone\_number}\}$ *(and $\{\text{email}\}$ when restricted to non-null values)*.
   - **Superkeys:** Any superset containing $\{\text{consumer\_id}\}$ or $\{\text{phone\_number}\}$ (e.g., $\{\text{consumer\_id}, \text{area\_id}\}$, $\{\text{phone\_number}, \text{consumer\_name}\}$).
   - **Prime Attributes:** `consumer_id`, `phone_number` *(plus `email` for non-null rows if treated as a key)*.
   - **Non-Prime Attributes:** `consumer_name`, `address`, `connection_date`, `consumer_type`, `area_id` *(and `email` under standard nullable semantics)*.

#### Member 3 Key, Closure & Prime Attribute Analysis (`Bills`)

3. **`Bills(bill_id, bill_number, consumer_id, reading_id, tariff_id, bill_date, due_date, units_billed, energy_charges, fixed_charges, tax_amount, total_amount, bill_status)`**
   - **Enforced Key FDs (from `PRIMARY KEY` & `UNIQUE` constraints in `03_bills.sql`):**
     - $FD_{\text{B1}}: \text{bill\_id} \rightarrow \{\text{bill\_number}, \text{consumer\_id}, \text{reading\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$
     - $FD_{\text{B2}}: \text{bill\_number} \rightarrow \{\text{bill\_id}, \text{consumer\_id}, \text{reading\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$
     - $FD_{\text{B3}}: \text{reading\_id} \rightarrow \{\text{bill\_id}, \text{bill\_number}, \text{consumer\_id}, \text{tariff\_id}, \text{bill\_date}, \text{due\_date}, \text{units\_billed}, \text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}, \text{total\_amount}, \text{bill\_status}\}$
   - **Generated-Column Arithmetic Dependency Note:** Because `total_amount` is defined in MySQL as `GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED`, the deterministic arithmetic expression $\{\text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}\} \rightarrow \text{total\_amount}$ holds across all rows. Because MySQL prohibits inserting or updating `total_amount` directly, this derived expression cannot cause update anomalies.
   - **Historical Snapshot Note:** `units_billed`, `energy_charges`, and `fixed_charges` are copied at billing time as historical invoice snapshots; therefore, `tariff_id` does **not** functionally determine `fixed_charges` or `energy_charges` across time if a tariff plan is later edited.
   - **Attribute Closures (under enforced key FDs):**
     - $\{\text{bill\_id}\}^+ = \text{all 13 attributes of } \text{Bills}$
     - $\{\text{bill\_number}\}^+ = \text{all 13 attributes of } \text{Bills}$
     - $\{\text{reading\_id}\}^+ = \text{all 13 attributes of } \text{Bills}$
     - Single non-key attributes determine only themselves within `Bills`, e.g., $\{\text{consumer\_id}\}^+ = \{\text{consumer\_id}\}$ and $\{\text{tariff\_id}\}^+ = \{\text{tariff\_id}\}$ (consumer and tariff master details reside in `Consumers` and `Tariff_Plans`).
   - **Candidate Keys:** $\{\text{bill\_id}\}$, $\{\text{bill\_number}\}$, and $\{\text{reading\_id}\}$.
   - **Superkeys:** Any superset of a candidate key, e.g., $\{\text{bill\_id}\}$, $\{\text{bill\_number}\}$, $\{\text{reading\_id}\}$, $\{\text{bill\_id}, \text{consumer\_id}\}$, $\{\text{bill\_number}, \text{bill\_date}\}$.
   - **Prime Attributes:** `bill_id`, `bill_number`, `reading_id`.
   - **Non-Prime Attributes:** `consumer_id`, `tariff_id`, `bill_date`, `due_date`, `units_billed`, `energy_charges`, `fixed_charges`, `tax_amount`, `total_amount`, `bill_status`.

## 2. Normal Form Verification

### First Normal Form (1NF)
<!-- Explain how atomic values, absence of repeating groups, and primary keys are satisfied across all tables. -->

- **Member 1 (`Areas`, `Consumers`):** Both tables satisfy 1NF because every column stores scalar, atomic values (e.g., single `phone_number`, single `area_name`, atomic `address` string), there are no repeating groups or multi-valued attributes, and each table defines a non-null primary key (`area_id`, `consumer_id`).
- **Member 3 (`Bills`):** `Bills` satisfies 1NF because every attribute holds a single atomic scalar value (no multi-valued tariff lists, repeating monthly columns, or nested payment arrays—payments are in `Payments`), and `bill_id` serves as a non-null primary key.
- *(Members 2 & 4 verification to be added.)*

### Second Normal Form (2NF)
<!-- Verify that no non-prime attribute is partially dependent on any candidate key (especially for tables with composite keys, if any). -->

- **Member 1 (`Areas`, `Consumers`):**
  - `Areas` has candidate keys `{area_id}` and `{area_name, city, pincode}`. Since all four attributes of `Areas` are prime attributes, there are zero non-prime attributes and therefore no partial functional dependencies.
  - `Consumers` has single-attribute candidate keys (`{consumer_id}`, `{phone_number}`). Because single-attribute keys have no proper non-empty subsets, partial dependency is impossible. Thus, both tables satisfy 2NF.
- **Member 3 (`Bills`):** All three candidate keys of `Bills` (`{bill_id}`, `{bill_number}`, `{reading_id}`) are single-attribute keys. A single-attribute key has no proper non-empty subset, so no non-prime attribute can be partially dependent on any candidate key. Thus, `Bills` is in 2NF.
- *(Members 2 & 4 verification to be added.)*

### Third Normal Form (3NF)
<!-- Verify that no transitive dependencies exist between non-prime attributes and candidate keys (e.g., separating Areas from Consumers, Tariff_Plans from Meters/Bills). -->

- **Member 1 (`Areas`, `Consumers`):** Both tables are in 3NF. By separating `Areas` from `Consumers`, the transitive dependency `consumer_id -> area_id -> {area_name, city, pincode}` is eliminated from `Consumers`. Within `Areas` and `Consumers` individually, no non-prime attribute functionally determines another non-prime attribute under the schema's enforced FDs.
- **Member 3 (`Bills`):** `Bills` eliminates transitive dependencies on `Consumers` (`consumer_id -> consumer_name, consumer_type, area_id`), `Meter_Readings` (`reading_id -> meter_id, reading_date, previous_reading, current_reading`), and `Tariff_Plans` (`tariff_id -> tariff_name, rate_per_unit, effective_from`) by referencing their foreign keys rather than duplicating master attributes. Under the enforced key FDs ($FD_{\text{B1}}, FD_{\text{B2}}, FD_{\text{B3}}$), no non-prime attribute determines another non-prime attribute, so `Bills` is in 3NF. *(Note: `total_amount` is a MySQL `STORED` generated column derived deterministically from `energy_charges + fixed_charges + tax_amount` rather than an independently updatable attribute; see BCNF note below.)*
- *(Members 2 & 4 verification to be added.)*

### Boyce-Codd Normal Form (BCNF)
<!-- For every non-trivial FD X -> Y, verify whether X is a superkey. Document any exceptions or justifications. -->

| Table | Highest Verified Normal Form | Notes / Decomposition Rationale |
| :--- | :--- | :--- |
| `Areas` | **BCNF** | Under enforced FDs (`area_id -> ...` and `{area_name, city, pincode} -> area_id`), every determinant is a superkey. No further decomposition is required. *(Note: Even if a domain assumption `pincode -> city` were assumed, `city` is prime so `Areas` would remain in 3NF, though not BCNF; decomposing `Pincodes` is unnecessary for this schema.)* |
| `Consumers` | **BCNF** | Under enforced FDs, every determinant (`{consumer_id}`, `{phone_number}`, and non-null `{email}`) is a superkey. Area attributes reside in `Areas`. No further decomposition is required. |
| `Tariff_Plans` | _TBD_ | _To be verified_ |
| `Meters` | _TBD_ | _To be verified_ |
| `Meter_Readings` | _TBD_ | _To be verified_ |
| `Bills` | **BCNF** *(under enforced key FDs)* | Under enforced key FDs (`bill_id -> ...`, `bill_number -> ...`, `reading_id -> ...`), every determinant is a candidate key (superkey), so `Bills` satisfies BCNF with no further decomposition required. *(Academic note: `total_amount` is a MySQL `GENERATED ALWAYS AS (energy_charges + fixed_charges + tax_amount) STORED` column; while $\{\text{energy\_charges}, \text{fixed\_charges}, \text{tax\_amount}\} \rightarrow \text{total\_amount}$ holds arithmetically, MySQL blocks direct updates to `total_amount`, preventing update anomalies while supporting Member 4's `Payments` triggers and views.)* |
| `Payments` | _TBD_ | _To be verified_ |

## 3. Lossless Join & Dependency Preservation

### Necessity of Further Decomposition (Member 1)
Both `Areas` and `Consumers` are **already in BCNF** under the approved schema and its enforced functional dependencies. Therefore, **no further decomposition of `Areas` or `Consumers` is necessary**—splitting either table further (for instance, creating a separate `Pincodes` or `Cities` table without a domain requirement) would introduce unnecessary joins without eliminating any anomalies.

The normalization step already applied in our relational design is the separation of `Areas` and `Consumers` from a combined consumer-area relation:
- Combined unnormalized/2NF relation: $R(\text{consumer\_id}, \text{consumer\_name}, \text{address}, \text{phone\_number}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id}, \text{area\_name}, \text{city}, \text{pincode})$
  - Contains the transitive dependency $\text{consumer\_id} \rightarrow \text{area\_id} \rightarrow \{\text{area\_name}, \text{city}, \text{pincode}\}$ (violating 3NF and BCNF).
- Decomposed into:
  - $R_1 = \text{Areas}(\underline{\text{area\_id}}, \text{area\_name}, \text{city}, \text{pincode})$
  - $R_2 = \text{Consumers}(\underline{\text{consumer\_id}}, \text{consumer\_name}, \text{address}, \text{phone\_number}, \text{email}, \text{connection\_date}, \text{consumer\_type}, \text{area\_id})$

### Lossless Join Verification
<!-- Demonstrate using attribute-intersection / chase test or binary decomposition rule that R1 ∩ R2 is a superkey of R1 or R2 for every decomposition. -->

For the binary decomposition of $R$ into $R_1$ (`Areas`) and $R_2$ (`Consumers`):
1. **Union condition:** $R_1 \cup R_2 = R$ (all attributes are retained).
2. **Intersection condition:** $R_1 \cap R_2 = \{\text{area\_id}\}$.
3. **Superkey test:** In $R_1$ (`Areas`), $\text{area\_id} \rightarrow \{\text{area\_name}, \text{city}, \text{pincode}\}$, so $\{\text{area\_id}\}$ is a candidate key (and therefore a **superkey**) of $R_1$.
4. **Conclusion:** Since $(R_1 \cap R_2) \rightarrow R_1$ holds, by the binary lossless-join theorem, $R_1 \bowtie R_2 = R$ is **lossless**—no spurious tuples are produced when joining `Consumers` and `Areas` on `area_id`.

*(Members 2 & 4 lossless join verification to be added.)*

### Member 3 Lossless Join & Dependency Preservation (`Bills`)

#### Necessity of Further Decomposition (`Bills`)
`Bills` is **already in BCNF** under its enforced key functional dependencies ($FD_{\text{B1}}, FD_{\text{B2}}, FD_{\text{B3}}$). No additional decomposition of `Bills` has been performed or is required—splitting `Bills` further would only add join overhead without removing any update, insertion, or deletion anomalies.

#### Project-Level Decomposition Context Involving `Bills`
At the overall project schema level, billing data is cleanly separated from master and reading tables (`Consumers`, `Meter_Readings`, `Tariff_Plans`, `Bills`) and from settlement transactions (`Payments`), preventing transitive dependencies (such as storing `consumer_name` or `tariff_name` inside `Bills`, or storing repeating payment fields inside `Bills`).

#### Lossless Join Verification (`Bills` Joins)
For every parent-child binary join between `Bills` and its referenced tables:
1. **`Bills` $\bowtie$ `Consumers`:** Intersection is $\{\text{consumer\_id}\}$, which is the `PRIMARY KEY` (superkey) of `Consumers`. By the binary lossless-join theorem, the join is **lossless**.
2. **`Bills` $\bowtie$ `Meter_Readings`:** Intersection is $\{\text{reading\_id}\}$, which is the `PRIMARY KEY` (superkey) of `Meter_Readings` (and also a candidate key of `Bills`). The join is **lossless**.
3. **`Bills` $\bowtie$ `Tariff_Plans`:** Intersection is $\{\text{tariff\_id}\}$, which is the `PRIMARY KEY` (superkey) of `Tariff_Plans`. The join is **lossless**.

#### Dependency Preservation Verification (`Bills`)
Every enforced functional dependency of `Bills`—$FD_{\text{B1}}$ (`bill_id -> ...`), $FD_{\text{B2}}$ (`bill_number -> ...`), and $FD_{\text{B3}}$ (`reading_id -> ...`)—resides wholly within the `Bills` relation and is enforced locally by `PRIMARY KEY (pk_bills)` and `UNIQUE` constraints (`uq_bills_number`, `uq_bills_reading`) without cross-table joins. Likewise, the derived formula for `total_amount` is enforced locally by the table's `GENERATED ALWAYS AS ... STORED` definition. Hence, all dependencies of `Bills` are **dependency-preserving**.

### Dependency Preservation Verification
<!-- Verify that the union of functional dependencies projected onto decomposed relations covers F+ (all original dependencies can be checked without joins). -->

Let $F$ be the set of functional dependencies on $R$:
- **Projected onto $R_1$ (`Areas`):** $F_1 = \{\text{area\_id} \rightarrow \{\text{area\_name}, \text{city}, \text{pincode}\},\; \{\text{area\_name}, \text{city}, \text{pincode}\} \rightarrow \text{area\_id}\}$.
- **Projected onto $R_2$ (`Consumers`):** $F_2 = \{\text{consumer\_id} \rightarrow R_2,\; \text{phone\_number} \rightarrow R_2\}$ *(plus non-null `email`)*.
- **Coverage check:** Every FD in $F$ resides wholly inside either $R_1$ or $R_2$, so $(F_1 \cup F_2)^+ = F^+$. Each dependency can be enforced locally on its own table using `PRIMARY KEY` and `UNIQUE` constraints without cross-table joins. Therefore, the decomposition is **dependency-preserving**.

*(Members 2 & 4 dependency preservation verification to be added.)*
