
USE DataWarehouse;
GO

/*
===============================================================================
DATA QUALITY CHECKS - SILVER LAYER
===============================================================================
Project: SQL Data Warehouse
Database: DataWarehouse
Schema: silver

Purpose:
    Validate the accuracy, consistency, completeness, and integrity
    of data after transformation from the Bronze to Silver layer.

    The checks cover all six Silver tables originating from CRM
    and ERP source systems.

Validation Areas:
    1. Primary key uniqueness and NULL values
    2. Unwanted leading and trailing spaces
    3. Data standardization and consistency
    4. Invalid or missing values
    5. Business rule validation
    6. Date consistency
    7. Referential integrity
    8. Bronze vs Silver record counts

Expected Results:
    Most violation queries should return zero rows.

    Some checks are informational and require manual review,
    including NULL dates, unmatched references, and row counts.

WARNING:
    This script is READ-ONLY.
    It does not modify any data in the warehouse.

    A successful query execution does not necessarily mean
    that all data quality checks have passed.

Usage:
    Open this script in SQL Server Management Studio (SSMS).
    Select the DataWarehouse database and execute.

Author:
    Nikhil Panicker

===============================================================================
*/

PRINT '============================================================';
PRINT 'STARTING SILVER LAYER DATA QUALITY VALIDATION';
PRINT '============================================================';


-- ################################################################
-- CRM SOURCE SYSTEM
-- ################################################################

PRINT '------------------------------------------------------------';
PRINT 'STARTING CRM DATA QUALITY CHECKS';
PRINT '------------------------------------------------------------';


-- ================================================================
-- 1. SILVER.CRM_CUST_INFO
-- ================================================================

PRINT '>> Validating silver.crm_cust_info';


-- Check 1.1: NULL or duplicate customer IDs
-- Business Rule: Each customer must have a unique, non-NULL ID.
-- Expectation: No Results

SELECT
    cst_id,
    COUNT(*) AS record_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1
    OR cst_id IS NULL;


-- Check 1.2: Unwanted spaces in customer names
-- Expectation: No Results

SELECT
    cst_id,
    cst_firstname,
    cst_lastname
FROM silver.crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname)
   OR cst_lastname <> TRIM(cst_lastname);


-- Check 1.3: Invalid marital status values
-- Expected Values: Single, Married, n/a
-- Expectation: No Results

SELECT
    cst_id,
    cst_marital_status
FROM silver.crm_cust_info
WHERE cst_marital_status IS NULL
   OR cst_marital_status NOT IN (
       'Single',
       'Married',
       'n/a'
   );


-- Check 1.4: Invalid gender values
-- Expected Values: Female, Male, n/a
-- Expectation: No Results

SELECT
    cst_id,
    cst_gndr
FROM silver.crm_cust_info
WHERE cst_gndr IS NULL
   OR cst_gndr NOT IN (
       'Female',
       'Male',
       'n/a'
   );


-- Check 1.5: Customer record counts
-- Deduplication means Silver may have fewer records than Bronze.
-- Expectation: Silver count equals distinct non-NULL Bronze IDs.

SELECT
    (SELECT COUNT(DISTINCT cst_id)
     FROM bronze.crm_cust_info) AS expected_customers,

    (SELECT COUNT(*)
     FROM silver.crm_cust_info) AS actual_customers;


PRINT '>> CRM Customer Quality Checks Completed';


-- ================================================================
-- 2. SILVER.CRM_PRD_INFO
-- ================================================================

PRINT '------------------------------------------------------------';
PRINT '>> Validating silver.crm_prd_info';


-- Check 2.1: NULL or duplicate product IDs
-- Expectation: No Results

SELECT
    prd_id,
    COUNT(*) AS record_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1
    OR prd_id IS NULL;


-- Check 2.2: Unwanted spaces in product names
-- Expectation: No Results

SELECT
    prd_id,
    prd_nm
FROM silver.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm);


-- Check 2.3: Missing or empty product names
-- Review any returned records.

SELECT
    prd_id,
    prd_nm
FROM silver.crm_prd_info
WHERE prd_nm IS NULL
   OR TRIM(prd_nm) = '';


-- Check 2.4: NULL or negative product costs
-- Business Rule: Product costs cannot be negative or NULL.
-- Zero costs are allowed by the project's current cleaning rule.
-- Expectation: No Results

SELECT
    prd_id,
    prd_cost
FROM silver.crm_prd_info
WHERE prd_cost IS NULL
   OR prd_cost < 0;


-- Check 2.5: Product line standardization
-- Expected Values: Mountain, Road, Other Sales, Touring, n/a
-- Expectation: No Results

SELECT
    prd_id,
    prd_line
FROM silver.crm_prd_info
WHERE prd_line IS NULL
   OR prd_line NOT IN (
       'Mountain',
       'Road',
       'Other Sales',
       'Touring',
       'n/a'
   );


-- Check 2.6: Invalid product date ranges
-- Business Rule: End date must not precede start date.
-- NULL end dates represent open-ended product versions.
-- Expectation: No Results

SELECT
    prd_id,
    prd_key,
    prd_start_dt,
    prd_end_dt
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;


-- Check 2.7: Product key and category completeness
-- Review any missing or empty identifiers.

SELECT
    prd_id,
    cat_id,
    prd_key
FROM silver.crm_prd_info
WHERE cat_id IS NULL
   OR TRIM(cat_id) = ''
   OR prd_key IS NULL
   OR TRIM(prd_key) = '';


-- Check 2.8: Bronze vs Silver product counts
-- Current transformation retains all product records.
-- Expectation: Matching counts.

SELECT
    (SELECT COUNT(*)
     FROM bronze.crm_prd_info) AS bronze_rows,

    (SELECT COUNT(*)
     FROM silver.crm_prd_info) AS silver_rows;


PRINT '>> CRM Product Quality Checks Completed';


-- ================================================================
-- 3. SILVER.CRM_SALES_DETAILS
-- ================================================================

PRINT '------------------------------------------------------------';
PRINT '>> Validating silver.crm_sales_details';


-- Check 3.1: Missing or empty sales order numbers
-- Expectation: No Results

SELECT
    sls_ord_num
FROM silver.crm_sales_details
WHERE sls_ord_num IS NULL
   OR TRIM(sls_ord_num) = '';


-- Check 3.2: Unwanted spaces in sales order numbers
-- Expectation: No Results

SELECT
    sls_ord_num
FROM silver.crm_sales_details
WHERE sls_ord_num <> TRIM(sls_ord_num);


-- Check 3.3: Sales, quantity and price consistency
-- Business Rule: Sales = Quantity * Price
-- Expectation: No Results

SELECT
    sls_ord_num,
    sls_sales,
    sls_quantity,
    sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price;


-- Check 3.4: NULL, zero or negative financial values
-- Business Rule: Sales, quantity and price must be positive.
-- Expectation: No Results

SELECT
    sls_ord_num,
    sls_sales,
    sls_quantity,
    sls_price
FROM silver.crm_sales_details
WHERE sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL
   OR sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0;


-- Check 3.5: Invalid shipping date order
-- Business Rule: Shipping date must not precede order date.
-- Expectation: No Results

SELECT
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt
FROM silver.crm_sales_details
WHERE sls_ship_dt < sls_order_dt;


-- Check 3.6: Invalid due date order
-- Business Rule: Due date must not precede order date.
-- Expectation: No Results

SELECT
    sls_ord_num,
    sls_order_dt,
    sls_due_dt
FROM silver.crm_sales_details
WHERE sls_due_dt < sls_order_dt;


-- Check 3.7: Missing sales dates
-- Informational: Review NULL dates produced during cleaning.

SELECT
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL
   OR sls_ship_dt IS NULL
   OR sls_due_dt IS NULL;


-- Check 3.8: Missing product or customer references
-- Expectation: No Results for required identifiers.

SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id
FROM silver.crm_sales_details
WHERE sls_prd_key IS NULL
   OR TRIM(sls_prd_key) = ''
   OR sls_cust_id IS NULL;


-- Check 3.9: Bronze vs Silver sales record counts
-- Current transformation preserves all sales records.
-- Expectation: Matching counts.

SELECT
    (SELECT COUNT(*)
     FROM bronze.crm_sales_details) AS bronze_rows,

    (SELECT COUNT(*)
     FROM silver.crm_sales_details) AS silver_rows;


PRINT '>> CRM Sales Quality Checks Completed';


PRINT '------------------------------------------------------------';
PRINT 'CRM DATA QUALITY CHECKS COMPLETED';
PRINT '------------------------------------------------------------';


-- ################################################################
-- ERP SOURCE SYSTEM
-- ################################################################

PRINT 'STARTING ERP DATA QUALITY CHECKS';
PRINT '------------------------------------------------------------';


-- ================================================================
-- 4. SILVER.ERP_CUST_AZ12
-- ================================================================

PRINT '>> Validating silver.erp_cust_az12';


-- Check 4.1: NULL or empty customer IDs
-- Expectation: No Results

SELECT
    CID,
    BDATE,
    GEN
FROM silver.erp_cust_az12
WHERE CID IS NULL
   OR TRIM(CID) = '';


-- Check 4.2: Unremoved NAS prefixes
-- Business Rule: Remove the NAS prefix from ERP customer IDs.
-- Expectation: No Results

SELECT
    CID
FROM silver.erp_cust_az12
WHERE CID LIKE 'NAS%';


-- Check 4.3: Duplicate customer IDs
-- Review any duplicates after standardization.

SELECT
    CID,
    COUNT(*) AS record_count
FROM silver.erp_cust_az12
GROUP BY CID
HAVING COUNT(*) > 1;


-- Check 4.4: Future birth dates
-- Business Rule: Birth date cannot be in the future.
-- Expectation: No Results

SELECT
    CID,
    BDATE
FROM silver.erp_cust_az12
WHERE BDATE > CAST(GETDATE() AS DATE);


-- Check 4.5: Gender standardization
-- Expected Values: Female, Male, n/a
-- Expectation: No Results

SELECT
    CID,
    GEN
FROM silver.erp_cust_az12
WHERE GEN IS NULL
   OR GEN NOT IN (
       'Female',
       'Male',
       'n/a'
   );


-- Check 4.6: Missing birth dates
-- Informational: Future source dates are converted to NULL.

SELECT
    COUNT(*) AS missing_birth_dates
FROM silver.erp_cust_az12
WHERE BDATE IS NULL;


-- Check 4.7: Bronze vs Silver record counts
-- Current transformation preserves all records.
-- Expectation: Matching counts.

SELECT
    (SELECT COUNT(*)
     FROM bronze.erp_cust_az12) AS bronze_rows,

    (SELECT COUNT(*)
     FROM silver.erp_cust_az12) AS silver_rows;


PRINT '>> ERP Customer Quality Checks Completed';


-- ================================================================
-- 5. SILVER.ERP_LOC_A101
-- ================================================================

PRINT '------------------------------------------------------------';
PRINT '>> Validating silver.erp_loc_a101';


-- Check 5.1: NULL or empty customer IDs
-- Expectation: No Results

SELECT
    CID,
    CNTRY
FROM silver.erp_loc_a101
WHERE CID IS NULL
   OR TRIM(CID) = '';


-- Check 5.2: Remaining hyphens in customer IDs
-- Business Rule: Customer IDs should not contain hyphens.
-- Expectation: No Results

SELECT
    CID
FROM silver.erp_loc_a101
WHERE CID LIKE '%-%';


-- Check 5.3: Duplicate standardized customer IDs
-- Review any returned records.

SELECT
    CID,
    COUNT(*) AS record_count
FROM silver.erp_loc_a101
GROUP BY CID
HAVING COUNT(*) > 1;


-- Check 5.4: Missing country values
-- Business Rule: Missing countries should be mapped to n/a.
-- Expectation: No Results

SELECT
    CID,
    CNTRY
FROM silver.erp_loc_a101
WHERE CNTRY IS NULL
   OR TRIM(CNTRY) = '';


-- Check 5.5: Unstandardized country codes
-- DE should be Germany.
-- US / USA should be United States.
-- Expectation: No Results

SELECT
    CID,
    CNTRY
FROM silver.erp_loc_a101
WHERE UPPER(TRIM(CNTRY)) IN ('DE', 'US', 'USA');


-- Check 5.6: Country distribution
-- Informational: Review all standardized country names.

SELECT
    CNTRY,
    COUNT(*) AS record_count
FROM silver.erp_loc_a101
GROUP BY CNTRY
ORDER BY record_count DESC;


-- Check 5.7: Bronze vs Silver record counts
-- Expectation: Matching counts.

SELECT
    (SELECT COUNT(*)
     FROM bronze.erp_loc_a101) AS bronze_rows,

    (SELECT COUNT(*)
     FROM silver.erp_loc_a101) AS silver_rows;


PRINT '>> ERP Location Quality Checks Completed';


-- ================================================================
-- 6. SILVER.ERP_PX_CAT_G1V2
-- ================================================================

PRINT '------------------------------------------------------------';
PRINT '>> Validating silver.erp_px_cat_g1v2';


-- Check 6.1: NULL or empty product category IDs
-- Expectation: No Results

SELECT
    ID,
    CAT,
    SUBCAT
FROM silver.erp_px_cat_g1v2
WHERE ID IS NULL
   OR TRIM(ID) = '';


-- Check 6.2: Duplicate product category IDs
-- Review duplicates before integrating with product data.

SELECT
    ID,
    COUNT(*) AS record_count
FROM silver.erp_px_cat_g1v2
GROUP BY ID
HAVING COUNT(*) > 1;


-- Check 6.3: Unwanted spaces in category fields
-- Expectation: No Results

SELECT
    ID,
    CAT,
    SUBCAT,
    MAINTENANCE
FROM silver.erp_px_cat_g1v2
WHERE ID <> TRIM(ID)
   OR CAT <> TRIM(CAT)
   OR SUBCAT <> TRIM(SUBCAT)
   OR MAINTENANCE <> TRIM(MAINTENANCE);


-- Check 6.4: Missing category or subcategory
-- Review records containing missing descriptions.

SELECT
    ID,
    CAT,
    SUBCAT
FROM silver.erp_px_cat_g1v2
WHERE CAT IS NULL
   OR TRIM(CAT) = ''
   OR SUBCAT IS NULL
   OR TRIM(SUBCAT) = '';


-- Check 6.5: Review maintenance values
-- Informational: Identify unexpected codes or categories.

SELECT
    MAINTENANCE,
    COUNT(*) AS record_count
FROM silver.erp_px_cat_g1v2
GROUP BY MAINTENANCE
ORDER BY record_count DESC;


-- Check 6.6: Bronze vs Silver record counts
-- Expectation: Matching counts.

SELECT
    (SELECT COUNT(*)
     FROM bronze.erp_px_cat_g1v2) AS bronze_rows,

    (SELECT COUNT(*)
     FROM silver.erp_px_cat_g1v2) AS silver_rows;


PRINT '>> ERP Product Category Quality Checks Completed';


PRINT '------------------------------------------------------------';
PRINT 'ERP DATA QUALITY CHECKS COMPLETED';
PRINT '------------------------------------------------------------';


-- ################################################################
-- CROSS-TABLE DATA INTEGRITY CHECKS
-- ################################################################

PRINT '============================================================';
PRINT 'STARTING CROSS-TABLE INTEGRITY CHECKS';
PRINT '============================================================';


-- ================================================================
-- 7.1 CHECK PRODUCT CATEGORY REFERENCES
-- ================================================================
-- Ensure product category IDs exist in the ERP category table.
-- Review any unmatched category identifiers.

SELECT DISTINCT
    p.cat_id
FROM silver.crm_prd_info AS p
LEFT JOIN silver.erp_px_cat_g1v2 AS c
    ON p.cat_id = c.ID
WHERE p.cat_id IS NOT NULL
  AND c.ID IS NULL;


-- ================================================================
-- 7.2 CHECK SALES PRODUCT REFERENCES
-- ================================================================
-- Ensure sales product keys exist in the cleaned product table.
-- Review any unmatched product keys.

SELECT DISTINCT
    s.sls_prd_key
FROM silver.crm_sales_details AS s
LEFT JOIN silver.crm_prd_info AS p
    ON s.sls_prd_key = p.prd_key
WHERE s.sls_prd_key IS NOT NULL
  AND p.prd_key IS NULL;


-- ================================================================
-- 7.3 CHECK SALES CUSTOMER REFERENCES
-- ================================================================
-- Ensure sales customer IDs exist in the CRM customer table.
-- Review any unmatched customer IDs.

SELECT DISTINCT
    s.sls_cust_id
FROM silver.crm_sales_details AS s
LEFT JOIN silver.crm_cust_info AS c
    ON s.sls_cust_id = c.cst_id
WHERE s.sls_cust_id IS NOT NULL
  AND c.cst_id IS NULL;


PRINT '============================================================';
PRINT 'CROSS-TABLE INTEGRITY CHECKS COMPLETED';
PRINT '============================================================';


-- ################################################################
-- FINAL SILVER LAYER RECORD COUNT SUMMARY
-- ################################################################

PRINT '============================================================';
PRINT 'SILVER LAYER RECORD COUNT SUMMARY';
PRINT '============================================================';

SELECT
    'crm_cust_info' AS table_name,
    (SELECT COUNT(*) FROM bronze.crm_cust_info) AS bronze_rows,
    (SELECT COUNT(*) FROM silver.crm_cust_info) AS silver_rows

UNION ALL

SELECT
    'crm_prd_info',
    (SELECT COUNT(*) FROM bronze.crm_prd_info),
    (SELECT COUNT(*) FROM silver.crm_prd_info)

UNION ALL

SELECT
    'crm_sales_details',
    (SELECT COUNT(*) FROM bronze.crm_sales_details),
    (SELECT COUNT(*) FROM silver.crm_sales_details)

UNION ALL

SELECT
    'erp_cust_az12',
    (SELECT COUNT(*) FROM bronze.erp_cust_az12),
    (SELECT COUNT(*) FROM silver.erp_cust_az12)

UNION ALL

SELECT
    'erp_loc_a101',
    (SELECT COUNT(*) FROM bronze.erp_loc_a101),
    (SELECT COUNT(*) FROM silver.erp_loc_a101)

UNION ALL

SELECT
    'erp_px_cat_g1v2',
    (SELECT COUNT(*) FROM bronze.erp_px_cat_g1v2),
    (SELECT COUNT(*) FROM silver.erp_px_cat_g1v2);


PRINT '============================================================';
PRINT 'SILVER LAYER DATA QUALITY VALIDATION COMPLETED';
PRINT '============================================================';

GO

