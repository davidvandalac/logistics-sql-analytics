# Courier Company Database System (Oracle SQL & PL/SQL)

A relational database and procedural logic project built in **Oracle SQL** and **PL/SQL** for managing the operations of a courier delivery company. This repository combines database design, advanced analytical/hierarchical SQL querying, and server-side business logic (stored procedures, functions, cursors, and exception handling).

---

## Overview

The system models and streamlines the core operations of a courier company:
- **Clients (`p_clienti`)**: Stores customer contact details and delivery addresses.
- **Packages (`p_pachete`)**: Tracks package weights (kg), delivery status (`livrat` / `nelivrat`), assigned client, and delivery route.
- **Routes (`p_rute`)**: Predefined delivery routes with distance (km), duration (hours), origin warehouse, and final destination.
- **Vehicles (`p_vehicule`)**: Fleet vehicles along with their maximum load capacity (kg).
- **Route–Vehicle Mapping (`p_rand_rute`)**: Many-to-many associative table linking routes to the vehicles operating on them.
- **Employees (`p_angajati`)**: Company personnel, including their organizational hierarchy (`id_manager`) and assigned vehicle (`id_vehicul`), if applicable.

---

## Entity-Relationship Diagram

```mermaid
erDiagram
    P_CLIENTI ||--o{ P_PACHETE : "orders"
    P_RUTE ||--o{ P_PACHETE : "transports"
    P_RUTE ||--o{ P_RAND_RUTE : "scheduled on"
    P_VEHICULE ||--o{ P_RAND_RUTE : "assigned to"
    P_VEHICULE ||--o{ P_ANGAJATI : "driven by"
    P_ANGAJATI ||--o{ P_ANGAJATI : "manages"

    P_CLIENTI {
        NUMBER(6) id_client PK
        VARCHAR2(20) nume
        VARCHAR2(100) adresa
        VARCHAR2(20) telefon
    }

    P_PACHETE {
        NUMBER(6) id_pachet PK
        NUMBER(4_1) greutate
        VARCHAR2(20) stare
        NUMBER(6) id_client FK
        NUMBER(6) id_ruta FK
    }

    P_RUTE {
        NUMBER(6) id_ruta PK
        NUMBER(5_2) distanta_km
        NUMBER(4_2) durata_ore
        VARCHAR2(20) origine
        VARCHAR2(20) destinatie
    }

    P_VEHICULE {
        NUMBER(6) id_vehicul PK
        NUMBER(6_2) capacitate_kg
    }

    P_RAND_RUTE {
        NUMBER(6) id_ruta PK, FK
        NUMBER(6) id_vehicul PK, FK
    }

    P_ANGAJATI {
        NUMBER(6) id_angajat PK
        VARCHAR2(20) nume
        NUMBER(6) id_manager FK
        NUMBER(6) id_vehicul FK
    }
```

---

## Repository Structure

```text
proiect-sgbd-curierat-oracle/
├── README.md                           # Project documentation & ER diagram
├── .gitignore                          # Ignores Oracle logs, temp, and OS files
└── sql/
    ├── 00_drop_schema.sql              # Optional cleanup script (drops tables & subprograms)
    ├── 01_schema.sql                   # Clean DDL for all 6 tables, PKs, and FKs
    ├── 02_seed_data.sql                # Sample dataset insertion + COMMIT
    ├── 03_interogari_avansate.sql      # Hierarchical, aggregate, and analytic SQL queries
    ├── 04_plsql_structuri_control.sql  # PL/SQL blocks: IF, CASE, FOR, WHILE, LOOP
    ├── 05_plsql_cursori.sql            # Implicit (SQL%ROWCOUNT) and explicit cursors
    ├── 06_plsql_exceptii.sql           # Predefined and user-defined exception handling
    ├── 07_plsql_proceduri.sql          # Stored procedures + test execution blocks
    └── 08_plsql_functii.sql            # Stored functions + test execution blocks
```

---

## Key Features & Concepts Covered

### 1. Advanced SQL (`03_interogari_avansate.sql`)
- **Hierarchical Queries**: Organizational tree traversal using `START WITH`, `CONNECT BY PRIOR`, `LEVEL`, `LPAD`, and `SYS_CONNECT_BY_PATH`.
- **Aggregations, Joins & Subqueries**: `GROUP BY`, `HAVING`, scalar subqueries, outer joins, `CASE` expressions, `NVL`, and `NOT EXISTS`.
- **Analytic / Window Functions**:
  - Cumulative package weight (`SUM() OVER ... ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`) globally and partitioned by route.
  - Route-level average package weight and deviation (`AVG() OVER (PARTITION BY id_ruta)`).
  - Heaviest package per route (`RANK() OVER (PARTITION BY id_ruta ORDER BY greutate DESC)`).
  - Moving average of vehicle capacities (`ROWS BETWEEN 1 PRECEDING AND CURRENT ROW`).
  - Cumulative subordinate count per manager (`COUNT(*) OVER (PARTITION BY id_manager ...)`).

### 2. Oracle PL/SQL (`04` – `08`)
- **Control Structures**: Anonymous blocks demonstrating `IF-ELSE`, `CASE`, `FOR`, `WHILE`, and basic `LOOP` constructs.
- **Cursors**: Implicit cursor attribute checking (`SQL%ROWCOUNT`) and explicit cursor processing (`OPEN`, `FETCH`, `CLOSE`, `%NOTFOUND`, `%ROWTYPE`).
- **Exception Handling**: Handling `NO_DATA_FOUND`, `OTHERS`, and custom business exceptions (`fara_pachete`, `capacitate_mica`, `fara_manager`).
- **Stored Procedures**:
  - `Pachete_client(p_id)` — Lists all packages and their weights for a given client.
  - `Actualizare_capacitate_vehicul(p_id, p_valoare)` — Updates a vehicle's load capacity with existence validation.
  - `Afisare_manager(p_id)` — Displays the direct manager of a specified employee.
- **Stored Functions**:
  - `Afisare_nume_manager()` — Iterates through all employees and invokes `Afisare_manager`.
  - `Calcul_greutate_pachete_client(p_id)` — Returns a formatted summary of a client's total package weight.
  - `Numar_subalterni(p_id)` — Returns the number of direct subordinates for a given employee.

---

## How to Run

### Prerequisites
- **Oracle Database** (11g / 12c / 19c / 21c / 23ai) or **Oracle Live SQL**
- **Oracle SQL Developer** or **SQL*Plus**

### Execution Steps
1. Enable console output in your SQL client to view `DBMS_OUTPUT` messages:
   ```sql
   SET SERVEROUTPUT ON;
   ```
2. Run the scripts in numerical order:
   1. `sql/01_schema.sql` — Creates all tables and constraints.
   2. `sql/02_seed_data.sql` — Populates the database with sample data.
   3. `sql/03_interogari_avansate.sql` — Executes the analytical and hierarchical SQL queries.
   4. `sql/04_plsql_structuri_control.sql` through `sql/08_plsql_functii.sql` — Runs the PL/SQL blocks and compiles/tests the stored procedures and functions.

> **Note:** Some scripts in `06_plsql_exceptii.sql` and `08_plsql_functii.sql` use substitution variables (`&a`) to prompt for interactive input in SQL Developer / SQL*Plus.

3. *(Optional)* To reset the schema and remove all created objects, run `sql/00_drop_schema.sql`.

---

## Tech Stack
- **Database**: Oracle Database
- **Languages**: Oracle SQL, PL/SQL
- **Tools**: Oracle SQL Developer, Mermaid.js

---

## Author
**David Vandalac**  
Faculty of Cybernetics, Statistics and Economic Informatics (CSIE) — Bucharest University of Economic Studies (ASE)
