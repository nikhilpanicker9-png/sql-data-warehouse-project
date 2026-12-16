
/*
===============================================================================
Database Initialization Script
===============================================================================
Script Purpose:
    This script initializes the 'DataWarehouse' database for the SQL
    Data Warehouse project.

    It checks whether the database already exists and, if it does,
    drops and recreates it.

    The script also creates three schemas within the database:
        - bronze: Stores raw data from source systems.
        - silver: Stores cleaned and standardized data.
        - gold: Stores business-ready data for reporting and analytics.

WARNING:
    Running this script will permanently delete the existing
    'DataWarehouse' database, including all tables, views,
    stored procedures, and stored data.

    Use this script only when you intend to reset the database.
    Do not execute it against a production database.
===============================================================================
*/

-- Step 1: Switch to the master database
-- This allows us to manage the DataWarehouse database.
USE master;
GO

-- Step 2: Check if DataWarehouse already exists
-- If it exists, close active connections and delete the database.
IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    -- Disconnect users and roll back active transactions immediately.
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    -- Permanently delete the existing database.
    DROP DATABASE DataWarehouse;
END;
GO

-- Step 3: Create a fresh DataWarehouse database
CREATE DATABASE DataWarehouse;
GO

-- Step 4: Switch to the newly created database
USE DataWarehouse;
GO

-- Step 5: Create the Bronze schema
-- Stores raw, unprocessed data from source systems.
CREATE SCHEMA bronze;
GO

-- Step 6: Create the Silver schema
-- Stores cleaned, standardized, and transformed data.
CREATE SCHEMA silver;
GO

-- Step 7: Create the Gold schema
-- Contains business-ready views for reporting and analytics.
CREATE SCHEMA gold;
GO
