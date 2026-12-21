
/*
===============================================================================
DDL Script: Bronze Layer Tables
===============================================================================
Project: SQL Data Warehouse
Database: DataWarehouse
Schema: bronze

Purpose:
    This script creates the tables in the Bronze layer of the
    Data Warehouse.

    The Bronze layer stores raw data from CRM and ERP source systems
    without applying business transformations.

Source Systems:
    CRM:
        - crm_cust_info
        - crm_prd_info
        - crm_sales_details

    ERP:
        - erp_cust_az12
        - erp_loc_a101
        - erp_px_cat_g1v2

WARNING:
    Running this script will drop existing Bronze tables and
    permanently delete all data stored in them.

    Use this script only when creating or resetting the
    Bronze layer.
===============================================================================
*/

USE DataWarehouse;
GO

-- =========================================================
-- CRM SOURCE SYSTEM
-- =========================================================

-- 1. CRM Customer Information
-- Stores raw customer data from the CRM system.

IF OBJECT_ID('bronze.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE bronze.crm_cust_info;
GO

CREATE TABLE bronze.crm_cust_info (
    cst_id INT,
    cst_key NVARCHAR(50),
    cst_firstname NVARCHAR(50),
    cst_lastname NVARCHAR(50),
    cst_marital_status NVARCHAR(50),
    cst_gndr NVARCHAR(50),
    cst_create_date DATE
);
GO


-- 2. CRM Product Information
-- Stores raw product information from the CRM system.

IF OBJECT_ID('bronze.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE bronze.crm_prd_info;
GO

CREATE TABLE bronze.crm_prd_info (
    prd_id INT,
    prd_key NVARCHAR(50),
    prd_nm NVARCHAR(50),
    prd_cost INT,
    prd_line NVARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE
);
GO


-- 3. CRM Sales Details
-- Stores raw sales transactions from the CRM system.

IF OBJECT_ID('bronze.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE bronze.crm_sales_details;
GO

CREATE TABLE bronze.crm_sales_details (
    sls_ord_num NVARCHAR(50),
    sls_prd_key NVARCHAR(50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt INT,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT
);
GO


-- =========================================================
-- ERP SOURCE SYSTEM
-- =========================================================

-- 4. ERP Customer Information
-- Stores customer identifiers, birth dates, and gender.

IF OBJECT_ID('bronze.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE bronze.erp_cust_az12;
GO

CREATE TABLE bronze.erp_cust_az12 (
    CID NVARCHAR(50),
    BDATE DATE,
    GEN NVARCHAR(50)
);
GO


-- 5. ERP Customer Location
-- Stores raw customer location data.

IF OBJECT_ID('bronze.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE bronze.erp_loc_a101;
GO

CREATE TABLE bronze.erp_loc_a101 (
    CID NVARCHAR(50),
    CNTRY NVARCHAR(50)
);
GO


-- 6. ERP Product Categories
-- Stores product categories, subcategories, and
-- maintenance information.

IF OBJECT_ID('bronze.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE bronze.erp_px_cat_g1v2;
GO

CREATE TABLE bronze.erp_px_cat_g1v2 (
    ID NVARCHAR(50),
    CAT NVARCHAR(50),
    SUBCAT NVARCHAR(50),
    MAINTENANCE NVARCHAR(50)
);
GO
