USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_erp_cust_az12
AS
BEGIN
    DECLARE
        @StartTime DATETIME,
        @EndTime   DATETIME;

    BEGIN TRY
        SET @StartTime = GETDATE();

        PRINT '>> Truncating Table: silver.erp_cust_az12';
        TRUNCATE TABLE silver.erp_cust_az12;

        PRINT '>> Inserting Data Into: silver.erp_cust_az12';
        INSERT INTO silver.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        (SELECT CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid)) ELSE cid END AS cid,
                CASE WHEN bdate > GETDATE() THEN NULL ELSE CAST (bdate AS DATE) END AS bdate,
                CASE WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male' WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female' ELSE 'n/a' END AS gen
         FROM   bronze.erp_cust_az12);

        SET @EndTime = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @StartTime, @EndTime) AS VARCHAR(20)) + ' seconds';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR OCCURRED DURING LOADING SILVER TABLE: silver.erp_cust_az12';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        THROW;
    END CATCH;
END;
GO