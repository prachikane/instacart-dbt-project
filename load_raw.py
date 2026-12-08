import duckdb

con = duckdb.connect('instacart.duckdb')
with open('load_to_duckdb.sql') as f:
    con.execute(f.read())
con.close()
print("Raw tables loaded.")

# to run this file run: python load_raw.py
# to check the output: 
# python -c "import duckdb; print(duckdb.connect('instacart.duckdb').execute('SELECT count(*) FROM instacart_raw.orders').fetchone())"

# then to run the dbt model: dbt run --select stg_orders