-- Check for the unwanted spaces
SELECT *
FROM   silver.erp_px_cat_g1v2
WHERE  cat != TRIM(cat)
       OR subcat != TRIM(subcat)
       OR maintenance != TRIM(maintenance);

-- Check for data standrization
SELECT DISTINCT cat
FROM   silver.erp_px_cat_g1v2;

SELECT DISTINCT subcat
FROM   silver.erp_px_cat_g1v2;

SELECT DISTINCT maintenance
FROM   silver.erp_px_cat_g1v2;