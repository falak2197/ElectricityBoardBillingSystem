# Normalization & Dependency Analysis

> **Instructions:** Complete this document jointly as a team after finalizing the relational schema. Record all functional dependencies, verify normalization stages (1NF, 2NF, 3NF, BCNF), and prove lossless join and dependency preservation for any decomposed relations. Do not record unverified results.

## 1. Functional Dependencies (FDs)

<!-- List the non-trivial functional dependencies for each table once attributes are finalized. -->

| Table | Candidate Key(s) | Functional Dependencies (X -> Y) |
| :--- | :--- | :--- |
| `Areas` | _TBD_ | _e.g., area_id -> ..._ |
| `Consumers` | _TBD_ | _e.g., consumer_id -> ..._ |
| `Tariff_Plans` | _TBD_ | _e.g., tariff_id -> ..._ |
| `Meters` | _TBD_ | _e.g., meter_id -> ..._ |
| `Meter_Readings` | _TBD_ | _e.g., reading_id -> ..._ |
| `Bills` | _TBD_ | _e.g., bill_id -> ..._ |
| `Payments` | _TBD_ | _e.g., payment_id -> ..._ |

## 2. Normal Form Verification

### First Normal Form (1NF)
<!-- Explain how atomic values, absence of repeating groups, and primary keys are satisfied across all tables. -->

_To be added._

### Second Normal Form (2NF)
<!-- Verify that no non-prime attribute is partially dependent on any candidate key (especially for tables with composite keys, if any). -->

_To be added._

### Third Normal Form (3NF)
<!-- Verify that no transitive dependencies exist between non-prime attributes and candidate keys (e.g., separating Areas from Consumers, Tariff_Plans from Meters/Bills). -->

_To be added._

### Boyce-Codd Normal Form (BCNF)
<!-- For every non-trivial FD X -> Y, verify whether X is a superkey. Document any exceptions or justifications. -->

| Table | Highest Verified Normal Form | Notes / Decomposition Rationale |
| :--- | :--- | :--- |
| `Areas` | _TBD_ | _To be verified_ |
| `Consumers` | _TBD_ | _To be verified_ |
| `Tariff_Plans` | _TBD_ | _To be verified_ |
| `Meters` | _TBD_ | _To be verified_ |
| `Meter_Readings` | _TBD_ | _To be verified_ |
| `Bills` | _TBD_ | _To be verified_ |
| `Payments` | _TBD_ | _To be verified_ |

## 3. Lossless Join & Dependency Preservation

### Lossless Join Verification
<!-- Demonstrate using attribute-intersection / chase test or binary decomposition rule that R1 ∩ R2 is a superkey of R1 or R2 for every decomposition. -->

_To be added._

### Dependency Preservation Verification
<!-- Verify that the union of functional dependencies projected onto decomposed relations covers F+ (all original dependencies can be checked without joins). -->

_To be added._
