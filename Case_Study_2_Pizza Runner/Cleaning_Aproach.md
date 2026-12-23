# 🍕 Pizza Runner — SQL Data Cleaning & Analysis

A SQL case study based on the **Pizza Runner** challenge from the [8 Week SQL Challenge](https://8weeksqlchallenge.com/).

This project focuses on understanding the raw data, investigating data-quality issues, cleaning inconsistent values, and reshaping multi-value columns so they can be used for analysis.

## Project objective

The goal is not to change data just to make it look clean. My approach is to:

1. Understand the structure of each table.
2. Profile the data and identify quality issues.
3. Create cleaned copies while keeping the original tables unchanged.
4. Apply transformations based on the issues found.
5. Validate the cleaned results before starting analysis.

## Repository structure

```text
Pizza-Runner-SQL/
│
├── README.md
├── 01_Pizza_Runner_Original_Data.sql
├── 02_Pizza_Runner_Data_Cleaning.sql
└── 03_Pizza_Runner_Analysis.sql
```

> The cleaning script expects the imported source tables to use the `pz_` prefix and requires MySQL 8.0+.

## Data cleaning workflow

```mermaid
flowchart TD
    A["Original Pizza Runner Tables"] --> B["Data Profiling"]
    B --> C["Inspect columns, data types and row counts"]
    C --> D["Identify NULLs, text NULLs, blanks, duplicates and multi-value fields"]

    D --> E["Customer Orders"]
    D --> F["Runner Orders"]
    D --> G["Pizza Recipes"]

    E --> E1["Create cleaned copy"]
    E1 --> E2["Standardize exclusions and extras missing values"]
    E2 --> E3["Identify exact duplicate"]
    E3 --> E4["Remove one confirmed duplicate"]
    E4 --> E5["Use JSON_TABLE to split extras and exclusions"]
    E5 --> H["Validate cleaned outputs"]

    F --> F1["Create cleaned copy"]
    F1 --> F2["Standardize missing values"]
    F2 --> F3["Remove km and minute unit text"]
    F3 --> F4["Convert columns to DATETIME, DECIMAL and INT"]
    F4 --> H

    G --> G1["Inspect comma-separated topping IDs"]
    G1 --> G2["Convert list to JSON array format"]
    G2 --> G3["Use JSON_TABLE to create one row per topping"]
    G3 --> H

    H --> I["Cleaned tables ready for SQL analysis"]
```

## 1. Data profiling

Before cleaning, I inspected all six tables using `SELECT *`, `DESCRIBE` and `COUNT(*)`.

| Table | What I checked |
|---|---|
| `pz_runners` | Column structure and registration dates |
| `pz_customer_orders` | Missing values, duplicate records and multi-value fields |
| `pz_runner_orders` | Missing values, inconsistent units and incorrect data types |
| `pz_pizza_names` | Pizza IDs and pizza names |
| `pz_pizza_recipes` | Comma-separated topping IDs |
| `pz_pizza_toppings` | Topping IDs and topping names |

**Why profiling first?** I wanted to understand what was wrong before deciding how to clean it. For example, a SQL `NULL`, an empty string (`''`) and the text `'null'` are different values in a database.

## 2. Customer orders cleaning

**Table:** `pz_customer_orders`

### Issues I identified

- `exclusions` and `extras` contained SQL `NULL`, empty strings and the literal text `'null'`.
- One exact duplicate record was present for order 4.
- Some rows contained multiple topping IDs in a single cell, separated by commas.

### My cleaning approach

**Step 1 — Create a cleaned copy**

I created `pz_customer_orders_clean` using `CREATE TABLE ... AS SELECT` so that the original table remained unchanged.

**Step 2 — Standardize missing values**

I converted empty strings and text `'null'` into SQL `NULL` in both `exclusions` and `extras`.

**Step 3 — Investigate duplicates**

I grouped records using all customer-order columns and used `HAVING COUNT(*) > 1` to identify exact duplicate rows.

After reviewing the duplicate, I removed one occurrence of the repeated order 4 record, retaining the other copy.

**Step 4 — Split extras and exclusions**

The original fields can contain multiple IDs, such as `1, 5` or `2, 6`. Keeping multiple IDs in one cell makes individual topping analysis difficult.

I used `JSON_TABLE()` to turn each comma-separated list into individual rows.

```text
Customer Orders Clean
        |
        +--------------------+
        |                    |
      Extras              Exclusions
        |                    |
    JSON_TABLE()         JSON_TABLE()
        |                    |
   pz_extras            pz_exclusions
   one ID per row       one ID per row
```

I kept the cleaned customer-order table as the order-level source and created separate tables for the exploded values.

## 3. Runner orders cleaning

**Table:** `pz_runner_orders`

### Issues I identified

- `pickup_time`, `distance` and `duration` were imported as `VARCHAR`.
- `distance` contained inconsistent formats such as `20km`, `13.4km`, `23.4` and `23.4 km`.
- `duration` contained formats such as `32 minutes`, `20 mins`, `40` and `15 minute`.
- `cancellation` contained SQL `NULL`, empty strings and text `'null'`.
- Missing pickup, distance and duration values were represented using the text `'null'`.

### My cleaning approach

| Column | Cleaning performed | Final data type |
|---|---|---|
| `pickup_time` | Standardized missing values | `DATETIME` |
| `distance` | Removed `km` and spaces | `DECIMAL(5,2)` |
| `duration` | Removed `minutes`, `minute`, `mins` and spaces | `INT` |
| `cancellation` | Converted blank and text `'null'` to SQL `NULL` | `VARCHAR` |

I created `pz_runner_orders_clean`, standardized the missing values, removed inconsistent unit text, and then changed the column data types using `ALTER TABLE`.

The original runner-orders table was retained.

## 4. Pizza recipes cleaning

**Table:** `pz_pizza_recipes`

### Issue I identified

The `toppings` column stored multiple topping IDs in one cell.

For example:

```text
pizza_id | toppings
---------|-----------------------
1        | 1, 2, 3, 4, 5, 6, 8, 10
2        | 4, 6, 7, 9, 11, 12
```

This structure makes it difficult to join individual toppings with the pizza toppings lookup table.

### My cleaning approach

I used `REPLACE()` and `CONCAT()` to convert the comma-separated values into a JSON array format. Then I used `JSON_TABLE()` to extract each topping ID into a separate row.

**Before**

```text
pizza_id | toppings
---------|----------------
1        | 1, 2, 3, 4, 5...
```

**After**

```text
pizza_id | topping_id
---------|-----------
1        | 1
1        | 2
1        | 3
1        | 4
1        | 5
...
```

The result was stored in `pz_pizza_recipes_clean`.

## 5. Final cleaned tables

| Cleaned table | Purpose |
|---|---|
| `pz_customer_orders_clean` | Standardized customer order records |
| `pz_extras` | Individual extra IDs linked to customer orders |
| `pz_exclusions` | Individual exclusion IDs linked to customer orders |
| `pz_runner_orders_clean` | Standardized runner and delivery information |
| `pz_pizza_recipes_clean` | One row per pizza and topping combination |

The original lookup tables (`pz_runners`, `pz_pizza_names` and `pz_pizza_toppings`) did not require the same transformations, so I retained them as source tables.

## SQL concepts used

- Data profiling with `SELECT`, `COUNT()` and `DESCRIBE`
- Conditional logic using `CASE WHEN`
- Aggregation using `GROUP BY`, `COUNT()` and `HAVING`
- Data manipulation using `UPDATE` and `DELETE`
- Creating cleaned tables using `CREATE TABLE AS SELECT`
- String manipulation using `TRIM()`, `LOWER()`, `REPLACE()` and `CONCAT()`
- Data type conversion using `ALTER TABLE`
- JSON transformation using `JSON_TABLE()`

## How to run the project

1. Import the original Pizza Runner data into a MySQL 8.0+ database.
2. Make sure the six source tables use the `pz_` prefix.
3. Open `02_Pizza_Runner_Data_Cleaning.sql` in MySQL Workbench.
4. Run the script section by section.
5. Review the validation queries and inspect the cleaned tables.
6. Continue with the analysis queries in `03_Pizza_Runner_Analysis.sql`.

## Important notes

- The source tables are not intentionally modified by the cleaning workflow.
- The duplicate removal is based on an exact repeated record that was reviewed before deletion.
- Extras and exclusions are split into separate tables; they are not kept as multiple IDs in a single cell in those output tables.
- The cleaning script uses MySQL-specific functionality, especially `JSON_TABLE()`, and is intended for MySQL 8.0+.

**Project:** Pizza Runner — 8 Week SQL Challenge  
**Database:** MySQL  
**Focus:** Data Profiling · Data Cleaning · Data Transformation · SQL
