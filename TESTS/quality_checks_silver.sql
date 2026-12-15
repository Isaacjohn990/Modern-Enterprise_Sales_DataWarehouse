/*
===============================================================================
Quality Checks for Silver Layer
===============================================================================
Script Purpose:
    This script performs data quality checks on the Silver layer to ensure:
    - Data consistency and accuracy
    - Standardization of values
    - Referential integrity
    - Business rule compliance

    Checks include:
        - Null or duplicate primary keys
        - Unwanted leading/trailing spaces in string fields
        - Data standardization and consistency
        - Invalid date ranges or illogical date orders
        - Consistency between related fields

Usage Notes:
    - Run this script AFTER executing Silver.load_silver
    - Zero rows returned = Check passed
    - Any rows returned = Data quality issue → Investigate and fix
    - Recommended to run as part of the daily/ETL validation process

===============================================================================
*/


-- ======================================================
-- Checks for data quality in 'Silver.crm_cust_info'
-- ======================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No Results
SELECT 
    cst_id,
    COUNT(*) AS duplicate_count
FROM Silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;



-- Check for unwanted spaces
-- Expectations: No results
SELECT 
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_gndr
FROM Silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)
   OR cst_lastname != TRIM(cst_lastname)
   OR cst_gndr != TRIM(cst_gndr);


-- Data Standardization & Consistency
SELECT DISTINCT cst_marital_status FROM Silver.crm_cust_info;
SELECT DISTINCT cst_gndr FROM Silver.crm_cust_info;


-- ====================================================================
-- Checking 'Silver.crm_prd_info'
-- ====================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No Results
SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM Silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Check for Unwanted Spaces
-- Expectation: No Results
SELECT prd_nm
FROM Silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- Check for NULLs or Negative Values in Cost
-- Expectation: No Results
SELECT prd_cost
FROM Silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;


-- Data Standardization & Consistency
SELECT DISTINCT prd_line FROM Silver.crm_prd_info;


-- Check for Invalid Date Orders (Start Date > End Date)
-- Expectation: No Results
SELECT *
FROM Silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- ====================================================================
-- Checking 'Silver.crm_sales_details'
-- ====================================================================
-- Check for Invalid Date Orders (Order Date > Shipping/Due Dates)
-- Expectation: No Results
SELECT *
FROM Silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt 
   OR sls_order_dt > sls_due_dt;


-- Check Data Consistency: Sales = Quantity * Price
-- Expectation: No Results
SELECT DISTINCT
    sls_sales,
    sls_quantity,
    sls_price
FROM Silver.crm_sales_details
WHERE sls_sales != sls_price * sls_quantity
   OR sls_sales IS NULL 
   OR sls_quantity IS NULL 
   OR sls_price IS NULL
   OR sls_sales <= 0 
   OR sls_quantity <= 0 
   OR sls_price <= 0
ORDER BY sls_sales, sls_price, sls_quantity;


-- ====================================================================
-- Checking 'Silver.erp_cust_AZ12'
-- ====================================================================
-- Identify Out-of-Range Dates
-- Expectation: No Future Dates (and review very old birthdates)
SELECT DISTINCT
    bdate
FROM Silver.erp_cust_AZ12
WHERE bdate < '1923-01-01' OR bdate > GETDATE();

-- Data Standardization & Consistency
SELECT DISTINCT gen FROM Silver.erp_cust_AZ12;


-- ====================================================================
-- Checking 'Silver.erp_loc_a101'
-- ====================================================================
-- Data Standardization & Consistency
SELECT DISTINCT cntry FROM Silver.erp_loc_a101;


-- ====================================================================
-- Checking 'Silver.erp_px_cat_g1v2'
-- ====================================================================
-- Check for Unwanted Spaces
-- Expectation: No Results
SELECT *
FROM Silver.erp_px_cat_g1v2
WHERE cat != TRIM(cat) 
   OR subcat != TRIM(subcat) 
   OR maintenance != TRIM(maintenance);

-- Data Standardization & Consistency
SELECT DISTINCT maintenance FROM Silver.erp_px_cat_g1v2;




















