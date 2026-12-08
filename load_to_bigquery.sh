#!/usr/bin/env bash
# Load the Instacart CSVs in ./data into BigQuery dataset `instacart_raw`,
# one table per CSV, table name = CSV basename (matches the dbt source
# definitions in models/schema.yml).
#
# Expected files (from the Kaggle "Instacart Market Basket Analysis"
# competition data page):
#   orders.csv, order_products__prior.csv, order_products__train.csv,
#   products.csv, aisles.csv, departments.csv
#
# Usage:
#   PROJECT=your-gcp-project ./load_to_bigquery.sh
#
# Requires: gcloud CLI authenticated (gcloud auth login) with BigQuery
# data-editor access on the project. Safe to re-run: --replace overwrites.
set -euo pipefail

PROJECT="${PROJECT:?Set PROJECT=your-gcp-project first}"
DATASET="instacart_raw"
DATA_DIR="$(cd "$(dirname "$0")" && pwd)/data"

# Create the dataset if it doesn't exist (US location, matches profiles.yml).
bq --project_id="$PROJECT" mk --dataset --location=US "$PROJECT:$DATASET" 2>/dev/null || true

for csv in "$DATA_DIR"/*.csv; do
  table="$(basename "$csv" .csv)"
  echo "Loading $table ..."
  bq --project_id="$PROJECT" load \
    --source_format=CSV \
    --autodetect \
    --allow_quoted_newlines \
    --replace \
    "$DATASET.$table" "$csv"
done

echo
echo "Done. Row counts:"
bq --project_id="$PROJECT" query --use_legacy_sql=false --format=pretty \
  "SELECT table_id, row_count FROM \`$PROJECT.$DATASET.__TABLES__\` ORDER BY table_id"
