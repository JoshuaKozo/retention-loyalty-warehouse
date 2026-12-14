IF DB_ID('kkbox_warehouse') IS NULL
    CREATE DATABASE kkbox_warehouse
GO

USE kkbox_warehouse;
ALTER DATABASE kkbox_warehouse SET RECOVERY SIMPLE;
GO

IF SCHEMA_ID('raw') IS NULL
    EXEC('CREATE SCHEMA raw');
GO
IF SCHEMA_ID('staging') IS NULL
    EXEC('CREATE SCHEMA staging');
GO
IF SCHEMA_ID('mart') IS NULL
    EXEC('CREATE SCHEMA mart');
GO

SELECT name FROM kkbox_warehouse.sys.schemas WHERE name IN ('raw', 'staging', 'mart');
SELECT name, recovery_model_desc FROM sys.databases WHERE name = 'kkbox_warehouse';
