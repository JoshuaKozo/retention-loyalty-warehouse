import duckdb
import os

os.makedirs("data/parquet", exist_ok=True)

con = duckdb.connect()

csv_names = ["train_v2", "transactions_v2", "transactions", "user_logs_v2", "members_v3", "user_logs"]
for name in csv_names:
    con.sql(f"COPY (SELECT * FROM read_csv('data/raw/{name}.csv')) TO 'data/parquet/{name}.parquet' (FORMAT parquet)")
    num_rows = con.sql(f"SELECT COUNT(*) FROM 'data/parquet/{name}.parquet'").fetchall()[0][0]
    print(f"Number of rows in {name}: {num_rows}")
