# logistics-sql-analytics
Relational database design and analytical SQL queries for a courier fleet

I designed a normalized relational schema for a courier and logistics company and wrote a set of 15 analytical queries on top of it. The database tracks clients, packages, delivery routes, vehicles and an internal employee reporting hierarchy. The queries cover hierarchical traversals, aggregations, anti-joins and window functions.

## Schema

The model consists of 6 tables with primary keys, foreign keys, a many-to-many associative table (`p_rand_rute`) linking routes to vehicles, and a self-referencing foreign key on `p_angajati` for the management hierarchy.

![ER Diagram](images/er_diagram.png)

| Table | Role | Key relationships |
|---|---|---|
| `p_clienti` | Client directory | Referenced by `p_pachete` |
| `p_pachete` | Packages with weight and delivery status | Links to `p_clienti` and `p_rute` |
| `p_rute` | Delivery routes (distance, duration, origin, destination) | Referenced by `p_pachete` and `p_rand_rute` |
| `p_vehicule` | Fleet vehicles and load capacity in kg | Referenced by `p_rand_rute` and `p_angajati` |
| `p_rand_rute` | Associative table mapping vehicles to routes | Composite PK (`id_ruta`, `id_vehicul`) |
| `p_angajati` | Employees, assigned vehicles and reporting lines | Self-referencing FK (`id_manager` → `id_angajat`) |

## Queries covered

| Category | Techniques used | What it answers |
|---|---|---|
| Hierarchical queries | `START WITH`, `CONNECT BY PRIOR`, `LEVEL`, `SYS_CONNECT_BY_PATH` | Full org chart with assigned vehicles and complete reporting paths from the general manager |
| Joins & aggregations | `INNER JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, scalar subqueries, `NVL` | Heavy-ordering clients, route coverage for above-average vehicles, vehicle utilization |
| Filtering & categorization | `CASE WHEN`, `NOT EXISTS` (anti-join) | Weight tiers (`mica`, `medie`, `mare`) and inactive clients with zero orders |
| Window functions | `SUM() OVER`, `AVG() OVER`, `RANK() OVER`, `COUNT() OVER`, `ROWS BETWEEN` | Running weight totals (overall and per route), deviation from route averages, heaviest package per route, 2-row moving average of fleet capacity |

## Files

```
01_schema.sql               # DDL script creating the 6 tables and constraints
02_seed_data.sql            # Sample records for testing all queries
03_analytical_queries.sql   # 15 hierarchical, aggregation and window-function queries
images/er_diagram.png       # Entity-Relationship diagram
```

## Running the code

Run the scripts in order in **Oracle SQL Developer** or **Oracle Live SQL**:

1. `01_schema.sql`
2. `02_seed_data.sql`
3. `03_analytical_queries.sql`

*Note: Table names, column names and sample values are in Romanian.*

Author: David Vandalac
