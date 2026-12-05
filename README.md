# Olist E-Commerce Analytics Engineering Pipeline (dbt + DuckDB)

An end-to-end analytics engineering project transforming 100k+ Brazilian e-commerce orders (Olist dataset) into a tested, star-schema data warehouse using **dbt Core**, **DuckDB**, **uv**, and **GitHub Actions**.

## Architecture & Data Lineage

This project implements a Medallion architecture to isolate raw source quirks from business metrics:

1. **Bronze (`seeds/` — `raw_*`):** Exact, unmodified ingestion of Olist CSV datasets (`orders`, `order_items`, `order_payments`, `customers`).
2. **Silver 1 (`models/staging/` — `stg_*`):** 1:1 cleaned views standardizing column names, casting timestamps/decimals, normalizing strings (`initcap`, `upper`), and enforcing source-level `unique` and `not_null` contracts.
3. **Silver 2 (`models/intermediate/` — `int_*`):** Modular transformations resolving grain mismatches (aggregating item-level and payment-level records to `order_id` grain without fan-out) before mart consumption.
4. **Gold (`models/marts/` — `dim_*`, `fct_*`):** Dimensional star schema materialized as tables/incremental models optimized for BI reporting:
   - `fct_orders` *(Incremental model with `unique_key='order_id'`)*
   - `dim_customers`

## Key Engineering Highlights

- **Fan-Out Prevention:** Pre-aggregated `stg_order_items` and `stg_order_payments` to `order_id` grain in intermediate models before joining to `stg_orders`, preventing Cartesian row duplication across multi-item, multi-installment orders.
- **Incremental Processing:** Configured `fct_orders` with `is_incremental()` high-water mark filtering and `unique_key` merge behavior to process new records efficiently.
- **Automated Data Quality Gatekeeping:** Combined generic schema tests (`unique`, `not_null`, `accepted_values`, `relationships`) with singular business-logic tests checking chronological delivery timestamps and item-to-payment reconciliation.
- **CI/CD Automation:** Every push and pull request triggers a GitHub Actions workflow using `uv` to execute `dbt parse`, `dbt build --full-refresh`, and a secondary incremental `dbt build` pass.

## Data Quality Findings

- Validated chronological order progression (`delivered_customer_at >= purchased_at`) and payment-to-item reconciliation (`total_payment_value` vs. `total_item_value + total_freight`) using singular SQL tests in `tests/`.

## Local Setup & Execution

### Prerequisites
- Python 3.11+ and [`uv`](https://docs.astral.sh/uv/)

### Run Locally
```bash
# 1. Clone the repository and install locked dependencies
git clone https://github.com/bhavsarvivek/olist-ecommerce-analytics
cd olist-ecommerce-analytics
uv sync

# 2. Build all seeds, models, and run data quality tests
uv run dbt build --full-refresh

# 3. Generate and serve interactive lineage documentation
uv run dbt docs generate
uv run dbt docs serve