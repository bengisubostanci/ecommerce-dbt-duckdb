# ecommerce-dbt-duckdb

An e-commerce data warehouse built with **dbt Core** and **DuckDB**. Raw customer, order and payment data flows through `staging`, `intermediate` and `marts` layers, with an incremental fact table, data tests and SCD Type 2 snapshots.

It runs entirely on your machine: DuckDB is an embedded database, so there is no server to set up.

## Tech stack

| Tool | Version |
| --- | --- |
| dbt Core | 1.12.8 |
| dbt-duckdb | 1.11.1 |
| Python | tested with 3.10 |

## Data flow

```mermaid
flowchart LR
    rc[raw_customers] --> sc[stg_customers]
    ro[raw_orders] --> so[stg_orders]
    rp[raw_payments] --> sp[stg_payments]
    so --> ioe[int_orders_enriched]
    sp --> ioe
    ioe --> fo[fct_orders]
    fo --> dc[dim_customers]
    sc --> dc
    sc --> snc[(snap_customers)]
    ioe --> sno[(snap_orders)]
```

| Layer | Model | Materialization | What it does |
| --- | --- | --- | --- |
| Staging | `stg_customers`, `stg_orders`, `stg_payments` | view | Casts types, trims text, lowercases emails, statuses and payment methods, converts cents to currency units |
| Intermediate | `int_orders_enriched` | view | Adds the total paid amount and payment methods to each order |
| Marts | `fct_orders` | incremental | One row per order, with `net_revenue` |
| Marts | `dim_customers` | table | One row per customer, with order count, lifetime net revenue and last order date |
| Snapshots | `snap_customers`, `snap_orders` | snapshot | Keeps the history of changed rows (SCD Type 2) |

`net_revenue` equals the paid amount for `completed` orders and is `0` for every other status.

## Getting started

### 1. Clone and install

```bash
git clone https://github.com/bengisubostanci/ecommerce-dbt-duckdb.git
cd ecommerce-dbt-duckdb
python -m venv .venv
```

Activate the virtual environment:

```bash
source .venv/bin/activate      # macOS / Linux
.venv\Scripts\activate         # Windows
```

Install dbt:

```bash
pip install dbt-core==1.12.8 dbt-duckdb==1.11.1
```

### 2. Configure the profile

Add this to `~/.dbt/profiles.yml` (on Windows, `%USERPROFILE%\.dbt\profiles.yml`):

```yaml
ecommerce_dwh:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: dev.duckdb
      threads: 4
```

Check the connection with `dbt debug`.

### 3. Run the pipeline

```bash
dbt seed       # load the CSV files
dbt run        # build the models
dbt snapshot   # record row history
dbt test       # run the data tests
```

Run `dbt seed` first. The staging models read the seeded tables through `source()`, so dbt does not know they depend on the seeds, and `dbt build` fails on an empty database. Once the seeds are loaded, `dbt build` works.

### 4. Browse the documentation

```bash
dbt docs generate
dbt docs serve
```

## Example output

`dim_customers`, built from the included seed data (selected columns):

| customer_id | first_name | city | total_orders | lifetime_net_revenue | last_order_date |
| --- | --- | --- | --- | --- | --- |
| 1 | Ahmet | Ankara | 2 | 150.0 | 2026-03-05 |
| 2 | Ayse | Istanbul | 2 | 370.0 | 2026-03-12 |
| 3 | Mehmet | Izmir | 1 | 420.0 | 2026-03-07 |
| 4 | Zeynep | Ankara | 1 | 0.0 | 2026-03-10 |
| 5 | Can | Bursa | 0 | 0.0 | |

`total_orders` counts orders of every status, while `lifetime_net_revenue` only includes completed ones.

## Incremental loading

On each run, `fct_orders` processes orders whose `order_date` is on or after the latest date already in the table, and replaces existing rows with the same `order_id`. If the model's columns change, the run fails (`on_schema_change='fail'`).

**Limitation:** a change to an older order, such as a later return, is not picked up by a normal run. Rebuild the fact table and the customer table that depends on it:

```bash
dbt run --select fct_orders+ --full-refresh
```

`snap_orders` does capture these changes, because it compares every order's status, paid amount and payment methods.

## Snapshots

Both snapshots use the `check` strategy and are stored in the `snapshots` schema. When a tracked column changes, dbt closes the old row by setting `dbt_valid_to` and adds a new one. The current version of a row has `dbt_valid_to` set to null.

| Snapshot | Tracked columns |
| --- | --- |
| `snap_customers` | `email`, `city`, `first_name`, `last_name` |
| `snap_orders` | `order_status`, `total_paid_amount`, `payment_methods` |

## Data tests

Seven tests are defined in `models/marts/_models.yml`:

| Column | Tests |
| --- | --- |
| `fct_orders.order_id` | `unique`, `not_null` |
| `fct_orders.customer_id` | `not_null`, `relationships` to `dim_customers` |
| `fct_orders.order_status` | `accepted_values`: `completed`, `returned`, `placed` |
| `dim_customers.customer_id` | `unique`, `not_null` |

## Project structure

```text
.
├── dbt_project.yml
├── dev.duckdb                 # prebuilt development database
├── seeds/                     # raw CSV data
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
└── snapshots/
    ├── snap_customers.sql
    └── snap_orders.sql
```
