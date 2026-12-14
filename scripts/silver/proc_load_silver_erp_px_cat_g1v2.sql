USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_erp_px_cat_g1v2
AS
BEGIN
    DECLARE
        @StartTime DATETIME,
        @EndTime   DATETIME;

    BEGIN TRY
        SET @StartTime = GETDATE();

        PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2';
        INSERT INTO silver.erp_px_cat_g1v2 (
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT id,
               cat,
               subcat,
               maintenance
        FROM   bronze.erp_px_cat_g1v2;

        SET @EndTime = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @StartTime, @EndTime) AS VARCHAR(20)) + ' seconds';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR OCCURRED DURING LOADING SILVER TABLE: silver.erp_px_cat_g1v2';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        THROW;
    END CATCH;
END;
GO