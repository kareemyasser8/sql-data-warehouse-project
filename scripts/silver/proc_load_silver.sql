/*
=========================================================
    Silver Layer - Master Load Procedure
=========================================================

IMPORTANT:
Before executing this script, make sure all individual
Silver layer stored procedures have been created.

Execute the following scripts first, in order:

1. proc_load_silver_crm_cust_info.sql
2. proc_load_silver_crm_prd_info.sql
3. proc_load_silver_crm_sales_details.sql
4. proc_load_silver_erp_cust_az12.sql
5. proc_load_silver_erp_loc_a101.sql
6. proc_load_silver_erp_px_cat_g1v2.sql

After creating all individual procedures, execute this
script to create the master stored procedure.

To load the Silver layer, execute load_silver.sql.

=========================================================
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    DECLARE
        @BatchStartTime DATETIME,
        @BatchEndTime   DATETIME;

    BEGIN TRY
        SET @BatchStartTime = GETDATE();

        PRINT '================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================';

        EXEC silver.load_crm_cust_info;
        EXEC silver.load_crm_prd_info;
        EXEC silver.load_crm_sales_details;
        EXEC silver.load_erp_cust_az12;
        EXEC silver.load_erp_loc_a101;
        EXEC silver.load_erp_px_cat_g1v2;

        SET @BatchEndTime = GETDATE();

        PRINT '================================';
        PRINT 'Silver Layer Loading Completed';
        PRINT 'Total Loading Duration: ' + CAST(DATEDIFF(SECOND, @BatchStartTime, @BatchEndTime) AS VARCHAR(20)) + ' seconds';
        PRINT '================================';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        THROW;
    END CATCH;
END;
GO
