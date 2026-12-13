-- Check For Customer IDs Not Found in CRM
-- Expectation: No Result
SELECT CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid)) ELSE cid END AS cid,
       bdate,
       gen
FROM   silver.erp_cust_az12
WHERE  CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid)) ELSE cid END NOT IN (SELECT DISTINCT cst_key
                                                                                       FROM   silver.crm_cust_info);

-- Identify Out of Range Birth Dates
-- Expectation: No Result
SELECT DISTINCT bdate
FROM   silver.erp_cust_az12
WHERE  bdate < '1900-01-01'
       OR bdate > GETDATE();

-- Data Standardization & Consistency Check
SELECT DISTINCT gen
FROM   silver.erp_cust_az12;

SELECT * 
FROM silver.erp_cust_az12;