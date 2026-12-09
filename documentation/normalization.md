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
| `Bills` | _TBD_ | _e.g., bill_id -> ..._ |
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

## 2. Normal Form Verification

### First Normal Form (1NF)
<!-- Explain how atomic values, absence of repeating groups, and primary keys are satisfied across all tables. -->

- **Member 1 (`Areas`, `Consumers`):** Both tables satisfy 1NF because every column stores scalar, atomic values (e.g., single `phone_number`, single `area_name`, atomic `address` string), there are no repeating groups or multi-valued attributes, and each table defines a non-null primary key (`area_id`, `consumer_id`).
- *(Members 2–4 verification to be added.)*

### Second Normal Form (2NF)
<!-- Verify that no non-prime attribute is partially dependent on any candidate key (especially for tables with composite keys, if any). -->

- **Member 1 (`Areas`, `Consumers`):**
  - `Areas` has candidate keys `{area_id}` and `{area_name, city, pincode}`. Since all four attributes of `Areas` are prime attributes, there are zero non-prime attributes and therefore no partial functional dependencies.
  - `Consumers` has single-attribute candidate keys (`{consumer_id}`, `{phone_number}`). Because single-attribute keys have no proper non-empty subsets, partial dependency is impossible. Thus, both tables satisfy 2NF.
- *(Members 2–4 verification to be added.)*

### Third Normal Form (3NF)
<!-- Verify that no transitive dependencies exist between non-prime attributes and candidate keys (e.g., separating Areas from Consumers, Tariff_Plans from Meters/Bills). -->

- **Member 1 (`Areas`, `Consumers`):** Both tables are in 3NF. By separating `Areas` from `Consumers`, the transitive dependency `consumer_id -> area_id -> {area_name, city, pincode}` is eliminated from `Consumers`. Within `Areas` and `Consumers` individually, no non-prime attribute functionally determines another non-prime attribute under the schema's enforced FDs.
- *(Members 2–4 verification to be added.)*

### Boyce-Codd Normal Form (BCNF)
<!-- For every non-trivial FD X -> Y, verify whether X is a superkey. Document any exceptions or justifications. -->

| Table | Highest Verified Normal Form | Notes / Decomposition Rationale |
| :--- | :--- | :--- |
| `Areas` | **BCNF** | Under enforced FDs (`area_id -> ...` and `{area_name, city, pincode} -> area_id`), every determinant is a superkey. No further decomposition is required. *(Note: Even if a domain assumption `pincode -> city` were assumed, `city` is prime so `Areas` would remain in 3NF, though not BCNF; decomposing `Pincodes` is unnecessary for this schema.)* |
| `Consumers` | **BCNF** | Under enforced FDs, every determinant (`{consumer_id}`, `{phone_number}`, and non-null `{email}`) is a superkey. Area attributes reside in `Areas`. No further decomposition is required. |
| `Tariff_Plans` | _TBD_ | _To be verified_ |
| `Meters` | _TBD_ | _To be verified_ |
| `Meter_Readings` | _TBD_ | _To be verified_ |
| `Bills` | _TBD_ | _To be verified_ |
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

*(Members 2–4 lossless join verification to be added.)*

### Dependency Preservation Verification
<!-- Verify that the union of functional dependencies projected onto decomposed relations covers F+ (all original dependencies can be checked without joins). -->

Let $F$ be the set of functional dependencies on $R$:
- **Projected onto $R_1$ (`Areas`):** $F_1 = \{\text{area\_id} \rightarrow \{\text{area\_name}, \text{city}, \text{pincode}\},\; \{\text{area\_name}, \text{city}, \text{pincode}\} \rightarrow \text{area\_id}\}$.
- **Projected onto $R_2$ (`Consumers`):** $F_2 = \{\text{consumer\_id} \rightarrow R_2,\; \text{phone\_number} \rightarrow R_2\}$ *(plus non-null `email`)*.
- **Coverage check:** Every FD in $F$ resides wholly inside either $R_1$ or $R_2$, so $(F_1 \cup F_2)^+ = F^+$. Each dependency can be enforced locally on its own table using `PRIMARY KEY` and `UNIQUE` constraints without cross-table joins. Therefore, the decomposition is **dependency-preserving**.

*(Members 2–4 dependency preservation verification to be added.)*
