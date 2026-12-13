USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_erp_cust_az12
AS
BEGIN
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
END;
GO