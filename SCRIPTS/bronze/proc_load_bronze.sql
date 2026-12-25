
/*

Stored Procedure: Load Bronze Layer (Source -> Bronze)

Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external
    CSV files. It performs a full load: truncates each table before loading.

    TODO: Update the file paths below to match your local datasets folder.

Usage Example:
    EXEC bronze.load_bronze;

*/
CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
	BEGIN
		BEGIN TRY
			PRINT '======================================================================';
        	PRINT 'Loading data into the Bronze layer...';
			PRINT '======================================================================';


			PRINT '-----------------------------------------------------------------------';
			PRINT'Loading CRM tables'
			PRINT '-----------------------------------------------------------------------';

			PRINT '>> Truncating Table: bronze.crm_cust_info';
			TRUNCATE TABLE bronze.crm_cust_info; --- To make the table empty before we start loading
			PRINT '>> Loading data into bronze.crm_cust_info from cust_info.csv';
			BULK INSERT Bronze.crm_cust_info
			FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
				);


			PRINT '>> Truncating Table: bronze.crm_Prd_info';
			TRUNCATE TABLE bronze.crm_prd_info;
			PRINT '>> Loading data into bronze.crm_prd_info from prd_info.csv';
			BULK INSERT bronze.crm_prd_info
			FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_crm\prd_info.csv' 
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
				);
		
		
			PRINT '>> Truncating Table: bronze.crm_sales_info';
			TRUNCATE TABLE bronze.crm_sales_info;
			PRINT '>> Loading data into Bronze.crm_sales_info from sales_details.csv';
			BULK INSERT bronze.crm_sales_info
			FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
				);


			PRINT '-------------------------------------------------';
			PRINT 'loading ERP tables';
			PRINT '-------------------------------------------------';

			PRINT '>> Truncating Table: bronze.erp_cust_AZ12';
			TRUNCATE TABLE bronze.erp_cust_AZ12;

			PRINT '>> Loading data into bronze.erp_cust_AZ12 from CUST_AZ12.csv';
			BULK INSERT bronze.erp_cust_AZ12
			FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
				);
		

			PRINT '>> Truncating Table: bronze.erp_loc_a101';
			TRUNCATE TABLE bronze.erp_loc_a101;

			PRINT '>> Loading data into bronze.erp_loc_a101 from LOC_A101.csv';
			BULK INSERT bronze.erp_loc_a101
			FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
				);
		
		
			PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
			TRUNCATE TABLE bronze.erp_px_cat_g1v2;

			PRINT '>> Loading data into bronze.erp_px_cat_g1v2 from PX_CAT_G1V2.csv';
			BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\Users\USER\Documents\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			ROWTERMINATOR = '\n',
			TABLOCK
			);

			PRINT '======================================================================';
    		PRINT 'Bronze layer loaded successfully.';
    		PRINT '======================================================================';
END;
GO
