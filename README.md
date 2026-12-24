# ecommerce-dbt-duckdb

E-commerce data warehouse built with **dbt Core** and **DuckDB** using a layered medallion architecture (`staging` → `intermediate` → `marts`), an incremental fact table, data quality tests, and SCD Type 2 snapshots.

## Tech Stack
- **dbt Core** (`1.12.8`)
- **DuckDB** (`dbt-duckdb 1.11.1`)
- **SQL & Jinja**

## Architecture & Project Structure

ecommerce_dwh/
├── seeds/
│   ├── raw_customers.csv
│   ├── raw_orders.csv
│   └── raw_payments.csv
├── models/
│   ├── staging/
│   │   ├── _sources.yml
│   │   ├── stg_customers.sql
│   │   ├── stg_orders.sql
│   │   └── stg_payments.sql
│   ├── intermediate/
│   │   └── int_orders_enriched.sql
│   └── marts/
│       ├── _models.yml
│       ├── dim_customers.sql
│       └── fct_orders.sql
├── snapshots/
│   ├── snap_customers.sql
│   └── snap_orders.sql
└── dbt_project.yml


Staging (view): Raw CSV seeds are loaded via dbt seed, typed, trimmed, and standardized.

Intermediate (view): Joins orders and payments into int_orders_enriched.

Marts (table / incremental):

dim_customers: Customer dimension table.

fct_orders: Incremental fact table keyed by order_id (on_schema_change='fail'), processing new or updated orders based on order_date.

Snapshots (SCD Type 2):

snap_customers and snap_orders track historical changes using strategy='check' with dbt_valid_from and dbt_valid_to.

Data Quality & Testing
Schema tests are defined in models/marts/_models.yml:

unique and not_null checks on primary keys.

relationships check between fct_orders and dim_customers.

accepted_values check on order_status.

How to Run
Activate your virtual environment and ensure dbt-core and dbt-duckdb are installed.

Run the pipeline in order:
dbt seed
dbt run
dbt snapshot
dbt test
For a full rebuild of the incremental model:
dbt run --select fct_orders --full-refresh
Generate and view the lineage graph and documentation locally:
dbt docs generate
dbt docs serve
