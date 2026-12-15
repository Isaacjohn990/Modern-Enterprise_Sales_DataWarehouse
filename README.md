# Modern Enterprise Sales Data Warehouse (SQL Server)

An end-to-end enterprise Data Warehouse and ETL pipeline built with Microsoft SQL Server (T-SQL) using the Medallion Architecture (Bronze, Silver, Gold) and Star Schema dimensional modeling. This project consolidates raw CRM and ERP sales data into clean, analytics-ready fact and dimension views.

# Architecture Overview

The warehouse follows a three-layer Medallion Architecture to progressively ingest, clean, and model enterprise data:


```text
+-------------------+       +-------------------+       +-------------------+       +-------------------+
|   Source Systems  |       |   Bronze Layer    |       |   Silver Layer    |       |    Gold Layer     |
|  (CRM & ERP CSVs) | ----> |  (Raw Ingestion)  | ----> | (Cleaned & Typed) | ----> |  (Star Schema)    |
+-------------------+       +-------------------+       +-------------------+       +-------------------+
  • cust_info.csv             • crm_cust_info             • Deduplicated keys         • dim_customers
  • prd_info.csv              • crm_prd_info              • Parsed DATE columns       • dim_products
  • sales_details.csv         • crm_sales_info            • Recalculated sales        • fact_sales
  • CUST_AZ12.csv             • erp_cust_AZ12             • Standardized codes
  • LOC_A101.csv              • erp_loc_a101              • Audit timestamps
  • PX_CAT_G1V2.csv           • erp_px_cat_g1v2
```





