
USE DataWarehouse;
GO

/*
===============================================================================
Stored Procedure: silver.load_silver
===============================================================================
Purpose:
    Cleans and transforms CRM and ERP data from the Bronze layer
    and loads the results into the Silver layer.

Loading Strategy:
    Full Load (TRUNCATE + INSERT INTO SELECT)

Source Systems:
    CRM:
        - crm_cust_info
        - crm_prd_info
        - crm_sales_details

    ERP:
        - erp_cust_az12
        - erp_loc_a101
        - erp_px_cat_g1v2

Features:
    - Full refresh of all six Silver tables.
    - Customer deduplication and standardization.
    - Product key, category, cost and date transformations.
    - Sales date, amount and price cleaning.
    - ERP customer and location standardization.
    - Execution time tracking using DATEDIFF.
    - Row count logging using PRINT.
    - TRY...CATCH error handling.
    - Transaction rollback if a load fails.

Parameters:
    None.

Usage Examples:
    -- Load all six Silver tables
    EXEC silver.load_silver;

    -- Verify the loaded data
    SELECT COUNT(*) FROM silver.crm_cust_info;
    SELECT COUNT(*) FROM silver.crm_prd_info;
    SELECT COUNT(*) FROM silver.crm_sales_details;

WARNING:
    Executing this procedure replaces all existing Silver data.
    It does not modify the Bronze layer.

    Successful execution does not guarantee that all business
    data-quality rules have passed.
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- ========================================================
    -- DECLARE EXECUTION TIME VARIABLES
    -- ========================================================

    DECLARE @start_time DATETIME2;
    DECLARE @end_time DATETIME2;
    DECLARE @batch_start_time DATETIME2 = SYSDATETIME();
    DECLARE @rows_inserted INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        PRINT '============================================================';
        PRINT 'STARTING SILVER LAYER DATA LOADING';
        PRINT '============================================================';

        -- ========================================================
        -- CRM SOURCE SYSTEM
        -- ========================================================

        PRINT '------------------------------------------------------------';
        PRINT 'STARTING CRM DATA TRANSFORMATIONS';
        PRINT '------------------------------------------------------------';


        -- ========================================================
        -- 1. CRM CUSTOMER INFORMATION
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------------------';
        PRINT '>> Truncating Table: silver.crm_cust_info';

        TRUNCATE TABLE silver.crm_cust_info;

        PRINT '>> Inserting Data Into: silver.crm_cust_info';

        INSERT INTO silver.crm_cust_info (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gndr,
            cst_create_date
        )
        SELECT
            cst_id,
            cst_key,

            -- Remove unwanted spaces
            TRIM(cst_firstname),
            TRIM(cst_lastname),

            -- Standardize marital status
            CASE
                WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                    THEN 'Single'
                WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                    THEN 'Married'
                ELSE 'n/a'
            END,

            -- Standardize gender
            CASE
                WHEN UPPER(TRIM(cst_gndr)) = 'F'
                    THEN 'Female'
                WHEN UPPER(TRIM(cst_gndr)) = 'M'
                    THEN 'Male'
                ELSE 'n/a'
            END,

            cst_create_date

        FROM (
            SELECT
                *,
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS flag_last
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) AS t

        WHERE flag_last = 1;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        -- ========================================================
        -- 2. CRM PRODUCT INFORMATION
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------------------';
        PRINT '>> Truncating Table: silver.crm_prd_info';

        TRUNCATE TABLE silver.crm_prd_info;

        PRINT '>> Inserting Data Into: silver.crm_prd_info';

        INSERT INTO silver.crm_prd_info (
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT
            prd_id,

            -- Extract category ID
            REPLACE(
                SUBSTRING(prd_key, 1, 5),
                '-', '_'
            ) AS cat_id,

            -- Extract product key
            SUBSTRING(
                prd_key, 7, LEN(prd_key)
            ) AS prd_key,

            -- Remove unwanted spaces
            TRIM(prd_nm),

            -- Replace NULL costs with zero
            ISNULL(prd_cost, 0),

            -- Standardize product lines
            CASE UPPER(TRIM(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales'
                WHEN 'T' THEN 'Touring'
                ELSE 'n/a'
            END,

            CAST(prd_start_dt AS DATE),

            -- Calculate end date using next product version
            CAST(
                DATEADD(
                    DAY,
                    -1,
                    LEAD(prd_start_dt) OVER (
                        PARTITION BY prd_key
                        ORDER BY prd_start_dt
                    )
                ) AS DATE
            )

        FROM bronze.crm_prd_info;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        -- ========================================================
        -- 3. CRM SALES DETAILS
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------------------';
        PRINT '>> Truncating Table: silver.crm_sales_details';

        TRUNCATE TABLE silver.crm_sales_details;

        PRINT '>> Inserting Data Into: silver.crm_sales_details';

        INSERT INTO silver.crm_sales_details (
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            sls_order_dt,
            sls_ship_dt,
            sls_due_dt,
            sls_sales,
            sls_quantity,
            sls_price
        )
        SELECT
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,

            -- Convert order date
            CASE
                WHEN sls_order_dt = 0
                  OR LEN(CAST(sls_order_dt AS VARCHAR(20))) != 8
                THEN NULL
                ELSE TRY_CONVERT(
                    DATE,
                    CAST(sls_order_dt AS VARCHAR(20)),
                    112
                )
            END,

            -- Convert shipping date
            CASE
                WHEN sls_ship_dt = 0
                  OR LEN(CAST(sls_ship_dt AS VARCHAR(20))) != 8
                THEN NULL
                ELSE TRY_CONVERT(
                    DATE,
                    CAST(sls_ship_dt AS VARCHAR(20)),
                    112
                )
            END,

            -- Convert due date
            CASE
                WHEN sls_due_dt = 0
                  OR LEN(CAST(sls_due_dt AS VARCHAR(20))) != 8
                THEN NULL
                ELSE TRY_CONVERT(
                    DATE,
                    CAST(sls_due_dt AS VARCHAR(20)),
                    112
                )
            END,

            -- Correct invalid sales amounts
            CASE
                WHEN sls_sales IS NULL
                  OR sls_sales <= 0
                  OR sls_sales != sls_quantity * ABS(sls_price)
                THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END,

            -- Preserve quantity
            sls_quantity,

            -- Correct missing or non-positive prices
            CASE
                WHEN sls_price IS NULL
                  OR sls_price <= 0
                THEN sls_sales / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END

        FROM bronze.crm_sales_details;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        PRINT '------------------------------------------------------------';
        PRINT 'CRM DATA TRANSFORMATIONS COMPLETED';
        PRINT '------------------------------------------------------------';


        -- ========================================================
        -- ERP SOURCE SYSTEM
        -- ========================================================

        PRINT 'STARTING ERP DATA TRANSFORMATIONS';
        PRINT '------------------------------------------------------------';


        -- ========================================================
        -- 4. ERP CUSTOMER INFORMATION
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.erp_cust_az12';

        TRUNCATE TABLE silver.erp_cust_az12;

        PRINT '>> Inserting Data Into: silver.erp_cust_az12';

        INSERT INTO silver.erp_cust_az12 (
            CID,
            BDATE,
            GEN
        )
        SELECT
            -- Remove NAS prefix
            CASE
                WHEN CID LIKE 'NAS%'
                    THEN SUBSTRING(CID, 4, LEN(CID))
                ELSE CID
            END,

            -- Replace future birth dates with NULL
            CASE
                WHEN BDATE > CAST(GETDATE() AS DATE)
                    THEN NULL
                ELSE BDATE
            END,

            -- Standardize gender values
            CASE
                WHEN UPPER(TRIM(GEN)) IN ('F', 'FEMALE')
                    THEN 'Female'

                WHEN UPPER(TRIM(GEN)) IN ('M', 'MALE')
                    THEN 'Male'

                ELSE 'n/a'
            END

        FROM bronze.erp_cust_az12;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        -- ========================================================
        -- 5. ERP CUSTOMER LOCATION
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------------------';
        PRINT '>> Truncating Table: silver.erp_loc_a101';

        TRUNCATE TABLE silver.erp_loc_a101;

        PRINT '>> Inserting Data Into: silver.erp_loc_a101';

        INSERT INTO silver.erp_loc_a101 (
            CID,
            CNTRY
        )
        SELECT
            -- Remove hyphens from customer IDs
            REPLACE(CID, '-', ''),

            -- Standardize country names
            CASE
                WHEN TRIM(CNTRY) = 'DE'
                    THEN 'Germany'

                WHEN TRIM(CNTRY) IN ('US', 'USA')
                    THEN 'United States'

                WHEN TRIM(CNTRY) = ''
                  OR CNTRY IS NULL
                    THEN 'n/a'

                ELSE TRIM(CNTRY)
            END

        FROM bronze.erp_loc_a101;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        -- ========================================================
        -- 6. ERP PRODUCT CATEGORIES
        -- ========================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------------------';
        PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';

        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2';

        -- Apply basic whitespace standardization
        INSERT INTO silver.erp_px_cat_g1v2 (
            ID,
            CAT,
            SUBCAT,
            MAINTENANCE
        )
        SELECT
            TRIM(ID),
            TRIM(CAT),
            TRIM(SUBCAT),
            TRIM(MAINTENANCE)

        FROM bronze.erp_px_cat_g1v2;

        SET @rows_inserted = @@ROWCOUNT;
        SET @end_time = SYSDATETIME();

        PRINT '>> Rows Inserted: ' +
            CAST(@rows_inserted AS NVARCHAR(20));

        PRINT '>> Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';


        PRINT '------------------------------------------------------------';
        PRINT 'ERP DATA TRANSFORMATIONS COMPLETED';
        PRINT '------------------------------------------------------------';


        -- ========================================================
        -- COMMIT TRANSACTION AND TRACK TOTAL EXECUTION TIME
        -- ========================================================

        COMMIT TRANSACTION;

        SET @end_time = SYSDATETIME();

        PRINT '============================================================';
        PRINT 'SILVER LAYER LOADING COMPLETED SUCCESSFULLY';

        PRINT 'Total Duration: ' +
            CAST(
                DATEDIFF(
                    SECOND,
                    @batch_start_time,
                    @end_time
                ) AS NVARCHAR(20)
            ) + ' seconds';

        PRINT '============================================================';

    END TRY

    BEGIN CATCH

        -- Roll back all changes if a catchable error occurs
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT '============================================================';
        PRINT 'ERROR OCCURRED DURING SILVER LAYER LOADING';
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        PRINT 'Error Number: ' +
            CAST(ERROR_NUMBER() AS NVARCHAR(20));

        PRINT 'Error State: ' +
            CAST(ERROR_STATE() AS NVARCHAR(20));

        PRINT '============================================================';

        THROW;

    END CATCH;

END;
GO
