USE kkbox_warehouse;
GO

TRUNCATE TABLE raw.members;
BULK INSERT raw.members
FROM '/data/raw/members_v3.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', TABLOCK);
GO

TRUNCATE TABLE raw.train;
BULK INSERT raw.train
FROM '/data/raw/train_v2.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', TABLOCK);
GO

TRUNCATE TABLE raw.transactions;
BULK INSERT raw.transactions
FROM '/data/raw/transactions.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', TABLOCK);
GO

TRUNCATE TABLE raw.transactions_v2;
BULK INSERT raw.transactions_v2
FROM '/data/raw/transactions_v2.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', TABLOCK);
GO

TRUNCATE TABLE raw.user_logs;
BULK INSERT raw.user_logs
FROM '/data/export/user_logs_window.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', TABLOCK);
GO


SELECT 'members' AS table_name, COUNT(*) AS n_rows FROM raw.members
UNION ALL
SELECT 'train', COUNT(*) FROM raw.train
UNION ALL
SELECT 'transactions', COUNT(*) FROM raw.transactions
UNION ALL
SELECT 'transactions_v2', COUNT(*) FROM raw.transactions_v2
UNION ALL
SELECT 'user_logs', COUNT(*) FROM raw.user_logs;
