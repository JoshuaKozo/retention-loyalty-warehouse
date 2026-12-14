-- Raw layer is one table per source file without cleaning
-- Dates stay as YYYYMMDD integers and every column allows NULL
-- Rerunnable as each table is dropped and recreated empty and loaded from the files

USE kkbox_warehouse;
GO

DROP TABLE IF EXISTS raw.members;
CREATE TABLE raw.members (
    msno VARCHAR(44) NULL,
    city INT NULL,
    bd INT NULL,
    gender VARCHAR(10) NULL,
    registered_via INT NULL,
    registration_init_time INT NULL
);
GO

DROP TABLE IF EXISTS raw.train;
CREATE TABLE raw.train (
    msno VARCHAR(44) NULL,
    is_churn TINYINT NULL
);
GO

DROP TABLE IF EXISTS raw.transactions;
CREATE TABLE raw.transactions (
    msno VARCHAR(44) NULL,
    payment_method_id INT NULL,
    payment_plan_days INT NULL,
    plan_list_price INT NULL,
    actual_amount_paid INT NULL,
    is_auto_renew TINYINT NULL,
    transaction_date INT NULL,
    membership_expire_date INT NULL,
    is_cancel TINYINT NULL
);
GO

DROP TABLE IF EXISTS raw.transactions_v2;
CREATE TABLE raw.transactions_v2 (
    msno VARCHAR(44) NULL,
    payment_method_id INT NULL,
    payment_plan_days INT NULL,
    plan_list_price INT NULL,
    actual_amount_paid INT NULL,
    is_auto_renew TINYINT NULL,
    transaction_date INT NULL,
    membership_expire_date INT NULL,
    is_cancel TINYINT NULL
);
GO

DROP TABLE IF EXISTS raw.user_logs;
CREATE TABLE raw.user_logs (
    msno VARCHAR(44) NULL,
    date INT NULL,
    num_25 INT NULL,
    num_50 INT NULL,
    num_75 INT NULL,
    num_985 INT NULL,
    num_100 INT NULL,
    num_unq INT NULL,
    total_secs FLOAT NULL
);
GO

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'raw' ORDER BY TABLE_NAME, ORDINAL_POSITION;
