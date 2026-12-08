-- Load raw Instacart CSVs into DuckDB, schema instacart_raw.
-- Re-run any time to refresh the raw tables.
-- Note: order_products__prior is skipped until that CSV is downloaded from Kaggle.

CREATE SCHEMA IF NOT EXISTS instacart_raw;

CREATE OR REPLACE TABLE instacart_raw.orders AS
SELECT * FROM read_csv_auto('data/orders.csv');

CREATE OR REPLACE TABLE instacart_raw.order_products__train AS
SELECT * FROM read_csv_auto('data/order_products__train.csv');

CREATE OR REPLACE TABLE instacart_raw.products AS
SELECT * FROM read_csv_auto('data/products.csv');

CREATE OR REPLACE TABLE instacart_raw.aisles AS
SELECT * FROM read_csv_auto('data/aisles.csv');

CREATE OR REPLACE TABLE instacart_raw.departments AS
SELECT * FROM read_csv_auto('data/departments.csv');

CREATE OR REPLACE TABLE instacart_raw.order_products__prior AS
SELECT * FROM read_csv_auto('data/order_products__prior.csv');

---- to run this file run the load_raw.py file.