-- Check For Nulls or Duplicates in Primary Key
-- Expectation: No Result
SELECT   cst_id,
         COUNT(*)
FROM     bronze.crm_cust_info
GROUP BY cst_id
HAVING   COUNT(*) > 1
         OR cst_id IS NULL;

-- Check for the unwanted spaces
-- Expectation: No Result
SELECT cst_firstname
FROM   bronze.crm_cust_info
WHERE  cst_firstname != TRIM(cst_firstname);

-- Check for the unwanted spaces
-- Expectation: No Result
SELECT cst_lastname
FROM   bronze.crm_cust_info
WHERE  cst_lastname != TRIM(cst_lastname);

SELECT DISTINCT cst_marital_status
FROM   bronze.crm_cust_info;