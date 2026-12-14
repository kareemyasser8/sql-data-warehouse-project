USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_crm_cust_info
AS
BEGIN
    DECLARE
        @StartTime DATETIME,
        @EndTime   DATETIME;

    BEGIN TRY
        SET @StartTime = GETDATE();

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
        SELECT cst_id,
               cst_key,
               TRIM(cst_firstname) AS cst_firstname,
               TRIM(cst_lastname) AS cst_lastname,
               CASE WHEN cst_marital_status = 'S' THEN 'Single' WHEN cst_marital_status = 'M' THEN 'Married' ELSE 'n/a' END AS cst_marital_status,
               CASE WHEN cst_gndr = 'F' THEN 'Female' WHEN cst_gndr = 'M' THEN 'Male' ELSE 'n/a' END AS cst_gndr,
               CAST (cst_create_date AS DATE) AS cst_create_date
        FROM   (SELECT *,
                       ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
                FROM   bronze.crm_cust_info
                WHERE  cst_id IS NOT NULL) AS T
        WHERE  flag_last = 1;

        SET @EndTime = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @StartTime, @EndTime) AS VARCHAR(20)) + ' seconds';
    END TRY
    BEGIN CATCH
        PRINT 'ERROR OCCURRED DURING LOADING SILVER TABLE: silver.crm_cust_info';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        THROW;
    END CATCH;
END;
GO