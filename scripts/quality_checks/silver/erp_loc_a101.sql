-- Check For Customer IDs Not Found in CRM
-- Expectation: No Result
SELECT 
       REPLACE(cid, '-', '') AS cid,
       cntry
FROM   silver.erp_loc_a101
WHERE REPLACE(cid, '-', '') NOT IN (SELECT DISTINCT cst_key
                    FROM   silver.crm_cust_info);

-- Data standirization & consistency check
SELECT DISTINCT  
        CASE
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('US','USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN  'n/a'
        ELSE cntry
       END cntry
FROM  silver.erp_loc_a101
ORDER BY cntry;

SELECT *
FROM   silver.erp_loc_a101;