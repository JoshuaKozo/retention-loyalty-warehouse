import duckdb

con = duckdb.connect()


con.sql(""" COPY(
            SELECT * FROM 'data/parquet/user_logs.parquet' WHERE date >= 20161001
            UNION ALL
            SELECT * FROM 'data/parquet/user_logs_v2.parquet')
            TO 'data/parquet/user_logs_window.parquet' (FORMAT parquet)
        """)

con.sql(""" SELECT MIN(date) AS min_date,
            MAX(date) AS max_date,
            COUNT(*) as n_rows 
            FROM 'data/parquet/user_logs_window.parquet'
        """).show()