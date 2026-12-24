
USE DataWarehouse;
GO

/*
===============================================================================
DDL Script: Silver Layer
===============================================================================
Project: SQL Data Warehouse
Database: DataWarehouse
Schema: silver

Purpose:
    Creates the tables in the Silver layer of the Data Warehouse.

    The Silver layer stores cleaned, standardized, and transformed
    data originating from the Bronze layer.

    This script defines six tables:
        1. silver.crm_cust_info
        2. silver.crm_prd_info
        3. silver.crm_sales_details
        4. silver.erp_cust_az12
        5. silver.erp_loc_a101
        6. silver.erp_px_cat_g1v2

    Each table includes a dwh_create_date column to track
    when records are inserted into the Silver layer.

Loading Strategy:
    Full Load (TRUNCATE + INSERT INTO SELECT)

WARNING:
    This script drops and recreates existing Silver tables.
    Executing it will permanently delete their stored data.

    Use only when initializing or resetting the Silver layer.
    Do not execute it just to upload the script to GitHub.
===============================================================================
*/


-- =========================================================
-- 1. CRM CUSTOMER INFORMATION
-- =========================================================

IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_cust_info;
GO

CREATE TABLE silver.crm_cust_info (
    cst_id INT,
    cst_key NVARCHAR(50),
    cst_firstname NVARCHAR(50),
    cst_lastname NVARCHAR(50),
    cst_marital_status NVARCHAR(50),
    cst_gndr NVARCHAR(50),
    cst_create_date DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO


-- =========================================================
-- 2. CRM PRODUCT INFORMATION
-- =========================================================

IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_prd_info;
GO

CREATE TABLE silver.crm_prd_info (
    prd_id INT,
    cat_id NVARCHAR(50),
    prd_key NVARCHAR(50),
    prd_nm NVARCHAR(50),
    prd_cost INT,
    prd_line NVARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO


-- =========================================================
-- 3. CRM SALES DETAILS
-- =========================================================

IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE silver.crm_sales_details;
GO

CREATE TABLE silver.crm_sales_details (
    sls_ord_num NVARCHAR(50),
    sls_prd_key NVARCHAR(50),
    sls_cust_id INT,
    sls_order_dt DATE,
    sls_ship_dt DATE,
    sls_due_dt DATE,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO


-- =========================================================
-- 4. ERP CUSTOMER INFORMATION
-- =========================================================

IF OBJECT_ID('silver.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE silver.erp_cust_az12;
GO

CREATE TABLE silver.erp_cust_az12 (
    CID NVARCHAR(50),
    BDATE DATE,
    GEN NVARCHAR(50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO


-- =========================================================
-- 5. ERP CUSTOMER LOCATION
-- =========================================================

IF OBJECT_ID('silver.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE silver.erp_loc_a101;
GO

CREATE TABLE silver.erp_loc_a101 (
    CID NVARCHAR(50),
    CNTRY NVARCHAR(50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO


-- =========================================================
-- 6. ERP PRODUCT CATEGORIES
-- =========================================================

IF OBJECT_ID('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE silver.erp_px_cat_g1v2;
GO

CREATE TABLE silver.erp_px_cat_g1v2 (
    ID NVARCHAR(50),
    CAT NVARCHAR(50),
    SUBCAT NVARCHAR(50),
    MAINTENANCE NVARCHAR(50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO

