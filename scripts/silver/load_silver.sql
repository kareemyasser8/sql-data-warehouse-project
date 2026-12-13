/*
=========================================================
    Silver Layer - Master Load Procedure
=========================================================

IMPORTANT:
Before executing this script, make sure all individual
Silver layer stored procedures have been created.

Execute the following scripts first, in order:

1. transform_crm_cust_info.sql
2. transform_crm_prd_info.sql
3. transform_crm_sales_details.sql
4. transform_erp_cust_az12.sql
5. transform_erp_loc_a101.sql
6. transform_erp_px_cat_g1v2.sql

After creating all individual procedures, execute this
script to create the master stored procedure.

To load the Silver layer, run:

EXEC silver.load_silver;

=========================================================
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    BEGIN TRY
        PRINT '================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================';

        EXEC silver.load_crm_cust_info;
        EXEC silver.load_crm_prd_info;
        EXEC silver.load_crm_sales_details;
        EXEC silver.load_erp_cust_az12;
        EXEC silver.load_erp_loc_a101;
        EXEC silver.load_erp_px_cat_g1v2;

        PRINT '================================';
        PRINT 'Silver Layer Loading Completed';
        PRINT '================================';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO
