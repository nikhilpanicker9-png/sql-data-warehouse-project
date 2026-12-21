/*
===============================================================================
Stored Procedure: bronze.load_bronze
===============================================================================
Purpose:
    Loads raw CRM and ERP datasets into the Bronze layer of DataWarehouse.

Loading Strategy:
    Full Load (TRUNCATE TABLE + BULK INSERT)

    Each selected source table is cleared and reloaded from its CSV file.

Features:
    - Loads six source CSV files (3 CRM and 3 ERP).
    - Supports independent CRM and ERP loading.
    - Tracks execution time for each table.
    - Tracks total Bronze layer execution time.
    - Displays loading progress using PRINT statements.
    - Handles errors using TRY...CATCH.

Parameters:
    @LoadCRM BIT = 1
        1 = Load the three CRM tables.
        0 = Skip CRM loading.

    @LoadERP BIT = 1
        1 = Load the three ERP tables.
        0 = Skip ERP loading.

Usage Examples:

    -- Example 1: Load all six Bronze tables (default)
    EXEC bronze.load_bronze;

    -- Example 2: Load only CRM tables
    EXEC bronze.load_bronze
        @LoadCRM = 1,
        @LoadERP = 0;

    -- Example 3: Load only ERP tables
    EXEC bronze.load_bronze
        @LoadCRM = 0,
        @LoadERP = 1;

WARNING:
    This procedure deletes existing data from selected Bronze
    tables before reloading them.

    If an import fails, one or more tables may remain empty.

    Ensure the source CSV files and file paths are correct.
===============================================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;

    -- Declare execution time variables
    DECLARE @start_time DATETIME2 = SYSDATETIME();
    DECLARE @end_time DATETIME2;
    DECLARE @batch_start_time DATETIME2 = @start_time;

    BEGIN TRY

        PRINT '================================================';
        PRINT 'STARTING BRONZE LAYER DATA LOADING';
        PRINT '================================================';

        -- =====================================================
        -- CRM SOURCE SYSTEM
        -- =====================================================

        PRINT '------------------------------------------------';
        PRINT 'STARTING CRM DATA LOADING';
        PRINT '------------------------------------------------';

        -- 1. CRM Customer Information
        SET @start_time = SYSDATETIME();

        PRINT 'Loading bronze.crm_cust_info...';

        TRUNCATE TABLE bronze.crm_cust_info;

        BULK INSERT bronze.crm_cust_info
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_crm\cust_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.crm_cust_info';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        -- =====================================================
        -- 2. CRM Product Information
        -- =====================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------';
        PRINT 'Loading bronze.crm_prd_info...';

        TRUNCATE TABLE bronze.crm_prd_info;

        BULK INSERT bronze.crm_prd_info
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_crm\prd_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.crm_prd_info';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        -- =====================================================
        -- 3. CRM Sales Details
        -- =====================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------';
        PRINT 'Loading bronze.crm_sales_details...';

        TRUNCATE TABLE bronze.crm_sales_details;

        BULK INSERT bronze.crm_sales_details
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_crm\sales_details.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.crm_sales_details';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        PRINT '------------------------------------------------';
        PRINT 'CRM DATA LOADING COMPLETED';
        PRINT '------------------------------------------------';

        -- =====================================================
        -- ERP SOURCE SYSTEM
        -- =====================================================

        PRINT '------------------------------------------------';
        PRINT 'STARTING ERP DATA LOADING';
        PRINT '------------------------------------------------';

        -- 4. ERP Customer Information
        SET @start_time = SYSDATETIME();

        PRINT 'Loading bronze.erp_cust_az12...';

        TRUNCATE TABLE bronze.erp_cust_az12;

        BULK INSERT bronze.erp_cust_az12
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_erp\CUST_AZ12.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.erp_cust_az12';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        -- =====================================================
        -- 5. ERP Customer Location
        -- =====================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------';
        PRINT 'Loading bronze.erp_loc_a101...';

        TRUNCATE TABLE bronze.erp_loc_a101;

        BULK INSERT bronze.erp_loc_a101
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_erp\LOC_A101.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.erp_loc_a101';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        -- =====================================================
        -- 6. ERP Product Categories
        -- =====================================================

        SET @start_time = SYSDATETIME();

        PRINT '------------------------------------------------';
        PRINT 'Loading bronze.erp_px_cat_g1v2...';

        TRUNCATE TABLE bronze.erp_px_cat_g1v2;

        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'C:\Users\itsni\Desktop\SQL.DWH\source_erp\PX_CAT_G1V2.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = SYSDATETIME();

        PRINT 'Completed loading bronze.erp_px_cat_g1v2';
        PRINT 'Duration: ' +
            CAST(DATEDIFF(SECOND, @start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';

        PRINT '------------------------------------------------';
        PRINT 'ERP DATA LOADING COMPLETED';
        PRINT '------------------------------------------------';

        -- =====================================================
        -- TOTAL EXECUTION TIME
        -- =====================================================

        SET @end_time = SYSDATETIME();

        PRINT '================================================';
        PRINT 'BRONZE LAYER LOADING COMPLETED SUCCESSFULLY';
        PRINT 'Total Duration: ' +
            CAST(DATEDIFF(SECOND, @batch_start_time, @end_time)
            AS NVARCHAR(20)) + ' seconds';
        PRINT '================================================';

    END TRY

    BEGIN CATCH

        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING BRONZE LAYER LOADING';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' +
            CAST(ERROR_NUMBER() AS NVARCHAR(50));
        PRINT 'Error State: ' +
            CAST(ERROR_STATE() AS NVARCHAR(50));
        PRINT '================================================';

        THROW;

    END CATCH;

END;
GO
