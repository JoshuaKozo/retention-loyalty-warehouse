import duckdb
import os

os.makedirs("data/export", exist_ok=True)

con = duckdb.connect()

con.sql("""COPY (SELECT * FROM 
'data/parquet/user_logs_window.parquet') 
TO 'data/export/user_logs_window.csv'
(FORMAT csv, HEADER)""")

con.sql("""SELECT COUNT(*) AS n_rows
        FROM read_csv('data/export/user_logs_window.csv')
        """).show()