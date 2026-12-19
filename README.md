# MySQL Lab

## What it is

A set of MySQL learning scripts covering relational schema design, guided exercises, normalization, advanced queries, and query optimization. Scripts are examples for MySQL 8+; several use MySQL Workbench client commands.

## Problem

Database topics are easier to compare when each example can be read and run independently. This lab groups the exercises by topic and includes sample queries, schemas, and execution-plan comparisons.

## Features

- One-to-many and many-to-many relationships, primary keys, foreign keys, and DDL.
- Guided CRUD exercises and common SQL filters.
- A denormalized sales table and a normalized relational design.
- Joins, subqueries, window functions, CTEs, set operations, transactions, procedures, and table locks.
- Before-and-after query plans illustrating sargable date filters and indexes.

## Related final project

The final online-bank database design, including its schema, indexes, business queries, and documentation, is maintained separately in [online-banking-sql](https://github.com/Criscarr26/online-banking-sql).

## Topics covered

- DDL: tables, primary and foreign keys, `AUTO_INCREMENT`, and cascading actions.
- One-to-many and many-to-many relationships with junction tables.
- Normalization and redundancy removal.
- Joins, aggregations, `GROUP BY`, and `HAVING`.
- Subqueries and CTEs, including a recursive CTE.
- Window functions: `ROW_NUMBER`, `SUM() OVER`, and `LAG`.
- `UNION` and `INTERSECT` / `EXCEPT` equivalents using `EXISTS`.
- Transactions (`START TRANSACTION`, `COMMIT`, `ROLLBACK`), procedures, and `LOCK TABLES`.
- Indexes and execution-plan analysis with `EXPLAIN`.

## How it works

Each `.sql` file contains SQL statements for one topic. Open a file in MySQL Workbench or run it with the MySQL client against a local development server. Some files create their own databases; the optimization lab creates isolated demo databases and inserts sample rows. The SQLya files are sequential exercises. Each part creates the databases it uses and runs from start to finish on a fresh disposable server. Constraint violations that teach primary-key, required-field, or value rules remain as commented statements with an `Expected error` explanation.

## Stack

- MySQL 8+
- MySQL Workbench or the `mysql` client
- Python 3 and SQLGlot for local MySQL dialect parsing tests

## Structure

- `01-fundamentos/` — university, store, and academic management schemas
- `02-ejercicios/` — SQLya guided exercises, split into two parts
- `03-normalizacion/` — sales data normalization from 1NF toward 3NF
- `04-consultas-avanzadas/` — advanced queries, transactions, and locking
- `05-optimizacion/` — query optimization examples with synthetic data
- `tests/` — local SQL syntax and fixture contract tests
- `requirements-test.txt` — pinned parser dependency for tests

## Setup

1. Install MySQL 8+ and start a local development instance.
2. Review the SQL file before running it. Some files create or replace databases.
3. Open the desired file in MySQL Workbench or run it from a MySQL client. For example:

   ```sql
   SOURCE 04-consultas-avanzadas/consultas-avanzadas.sql;
   ```

4. For local parser tests, create a Python virtual environment and install the test dependency:

   ```sh
   python -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements-test.txt
   ```

   On macOS or Linux, use `./.venv/bin/python` in place of the Windows path.

### Database reset behavior

These demo scripts drop and recreate their named database each time they run:

- `01-fundamentos/tienda.sql` resets `tienda_2`.
- `03-normalizacion/ventas-normalizacion.sql` resets `ventas`.
- `04-consultas-avanzadas/consultas-avanzadas.sql` resets `practicas_avanzadas`.
- `05-optimizacion/optimizacion-consultas.sql` resets `mysql_lab_optimization_demo` and `mysql_lab_social_demo`.

Do not run those files against a server where those databases contain data you need. `01-fundamentos/gestion-academica.sql` (`estudiantes`, `pacientes`), `01-fundamentos/universidad.sql` (`universidad`) and the two parts of `02-ejercicios/` never delete a database: on a second run they stop with error 1007, *database exists*. The two parts of the exercises also reuse names such as `libros` and `empleados`, so run each part on its own disposable server and drop its databases before running it again.

## Usage

Run one topic at a time. For example, `05-optimizacion/optimizacion-consultas.sql` creates its own two demo databases, loads synthetic rows, and compares `EXPLAIN` plans for date filtering and indexes. The date predicates use inclusive start and exclusive end bounds, so rows later on the last day remain included.

## Tests

From the repository root, run:

```sh
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

Tests parse every SQL file using SQLGlot's MySQL dialect and check that the optimization examples declare their isolated demo databases, seed synthetic rows, and use consistent date-range bounds. These tests check syntax and source contracts. As an additional runtime check, the eight SQL files were executed on a temporary MySQL 9.0.1 server, each one starting from an empty server, and all of them finished without errors:

| Script | Databases and tables created |
| --- | --- |
| `gestion-academica.sql` | `estudiantes` (3), `pacientes` (3) |
| `tienda.sql` | `tienda_2` (4) |
| `universidad.sql` | `universidad` (5) |
| `sqlya-parte-1.sql` | 5 databases, 6 tables |
| `sqlya-parte-2.sql` | 9 databases, 12 tables |
| `ventas-normalizacion.sql` | `ventas` (6) |
| `consultas-avanzadas.sql` | `practicas_avanzadas` (7) |
| `optimizacion-consultas.sql` | `mysql_lab_optimization_demo` (4), `mysql_lab_social_demo` (3) |

The four scripts that reset their own database were executed twice in a row and returned the same output both times. This does not validate production query plans or other MySQL versions.

## Synthetic data and simulations

Example names, dates, products, users, transactions, and other sample rows are synthetic educational data. Each SQL module includes a comment identifying its sample rows. The optimizer dataset is deliberately small and is not a benchmark; query plans and timings vary with MySQL version, data volume, indexes, and configuration.

## Limitations

- Runtime validation used MySQL 9.0.1; behavior can vary on older server versions.
- SQLGlot parsing cannot replace runtime checks against the target MySQL server.
- Query plans and timings depend on server version, data volume, indexes, and configuration.
- Some examples intentionally use basic data types and omit production-grade constraints or security controls.

## Next steps

- Record expected result rows for each module and review query plans on the target MySQL version.
- Add optional MySQL integration tests for schemas, procedures, and query plans.

## License

[MIT](LICENSE)
