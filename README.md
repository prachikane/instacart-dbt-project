# Instacart Orders Analytics — dbt + BigQuery

An analytics engineering project built on the Instacart Market Basket
dataset: ~3.4 million US grocery delivery orders from ~206,000 users and
~49,700 products across 134 aisles and 21 departments.

The project models raw order data into a tested star schema with a metrics
layer where every metric is defined exactly once — so dashboards built on
top can never disagree with each other.

## Stack

- **dbt** — transformations, tests, and documentation
- **BigQuery** — warehouse
- **Airflow** — daily orchestration (load raw → `dbt run` → `dbt test`)

## Architecture

```
sources (raw CSVs, untouched)
  └─ staging/    one model per raw table: rename, cast, dedupe
       └─ marts/ star schema + metrics
            ├─ fct_order_items   one row per order line (prior + train)
            ├─ fct_orders        one row per order, with basket size
            ├─ dim_products      product + aisle + department
            ├─ dim_users         per-user aggregates
            ├─ mart_metrics_by_order_number
            └─ mart_department_share
```

## Metrics (defined once)

| Metric | Definition |
|---|---|
| Basket size (AOV proxy) | Order lines per order. The dataset has no prices, so this is **items, not dollars**. |
| Reorder rate | Order lines with `reordered = 1` / all order lines |
| Orders per user | Count of orders per `user_id` |
| Retention — 180-day activity | Share of users whose cumulative observed activity reaches ≥ 180 days (a lower bound — gaps are capped at 30 days in the source) |
| Retention — loyalty depth | Share of users reaching their 10th order |
| Department share | Each department's share of all order lines |
| Avg days between orders | Mean of `days_since_prior_order` (first orders excluded) |

Full definitions, grains, and exclusions: [`docs/metrics.md`](docs/metrics.md).

## Data quality

- `unique` + `not_null` on every primary key
- `accepted_values` on `eval_set`, `order_dow`, `order_hour_of_day`, `reordered`
- `relationships` tests on every foreign key
- A reconciliation test (`tests/reconcile_order_items.sql`) proving fact
  lines = staged lines and the order rollup sums back to the fact

## Dataset notes

Source: [Instacart Market Basket Analysis](https://www.kaggle.com/competitions/instacart-market-basket-analysis/data) (Kaggle).

- **No prices** — GMV / dollar AOV cannot be computed; basket size is the proxy.
- **No calendar dates** — timing is order sequence (`order_number`,
  day-of-week, hour, days since prior order).
- **`days_since_prior_order` is capped at 30** — cumulative-day figures are lower bounds.
- **Test orders have no line items**, so line-level facts cover prior + train orders.

Raw CSVs are not committed to this repo — download them from Kaggle into `data/`.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
gcloud auth login
PROJECT=your-gcp-project ./load_to_bigquery.sh   # loads data/*.csv into dataset instacart_raw
cp profiles.yml.example ~/.dbt/profiles.yml       # fill in your GCP project
dbt run
dbt test
```

## Status

Scaffold complete: staging models, star schema, metrics layer, and tests
in place; models verified with a local run (12 models, 34 tests passing).
BigQuery run and dashboard in progress.
