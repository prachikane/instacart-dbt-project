# Metrics — defined once

Every metric below is defined in exactly one place (the mart named in the
table). Dashboards read the marts, never raw tables. This is the governance
pattern from her Walmart metrics migration (5+ tables defining the same
metrics differently → one standardized schema with validation tests).

## Honest limits of this dataset (read first)

- **No prices.** The Instacart release has no price or revenue column, so
  GMV and dollar AOV **cannot** be computed. Basket size (items per order)
  is the honest AOV proxy. Never present basket size as dollars.
- **No calendar dates.** Orders carry `order_dow` (0–6), `order_hour_of_day`
  (0–23), `order_number` (the user's 1st, 2nd, 3rd… order) and
  `days_since_prior_order`. Time-based analysis runs on order sequence,
  not dates.
- **`days_since_prior_order` is capped at 30** in the source data. Any
  cumulative-days figure is a lower bound on true elapsed time.
- **The sample is users with 4–100 orders.** "Share of users with a 2nd
  order" is trivially 100% — do not report it as retention.
- **Test orders have no line items** (predicting them was the Kaggle task),
  so line-level facts cover prior + train orders only.

| Metric | Definition | Grain | Exclusions / notes | Defined in |
|---|---|---|---|---|
| Basket size (AOV proxy) | count of order lines per order; averaged where shown | order / order_number | prior + train orders only; **items, not dollars** | `fct_orders`, `mart_metrics_by_order_number` |
| Reorder rate | order lines with `reordered = 1` / all order lines | order_number / department / user | first orders have no reorders by definition | `mart_metrics_by_order_number`, `mart_department_share`, `dim_users` |
| Orders per user | count of orders per `user_id` | user | includes test orders (they exist in `orders`) | `dim_users` |
| Retention — 180-day activity | share of users whose cumulative observed activity (`sum(days_since_prior_order)`) reaches ≥ 180 days | user | **lower bound** — gaps are capped at 30 days, so true elapsed time is ≥ this | `dim_users.reached_180d` |
| Retention — loyalty depth | share of users reaching `order_number ≥ 10` | user | cleaner than 180-day here, given the 30-day cap | `dim_users.reached_10_orders` |
| Repeat within 30 days | share of non-first orders with `days_since_prior_order ≤ 30` | order | the cap means "≤30" includes exactly-30 values that may be longer in reality | derivable from `fct_orders` |
| Department share | order lines in department / all order lines | department | prior + train lines only | `mart_department_share` |
| Avg days between orders | mean of `days_since_prior_order` (non-null) | order_number / user | first orders excluded (null gap) | `mart_metrics_by_order_number`, `dim_users` |

**Reconciliation check:** lines in `fct_order_items` must equal staged lines
(prior + train), and `sum(fct_orders.basket_size)` must equal the fact count
— see `tests/reconcile_order_items.sql`. If they ever disagree, the mart is
wrong, not the dashboard.
