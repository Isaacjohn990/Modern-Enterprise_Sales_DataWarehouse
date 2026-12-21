# Modern Enterprise Sales Data Warehouse (SQL Server)

An end-to-end enterprise Data Warehouse and ETL pipeline built with **Microsoft SQL Server (T-SQL)** using the **Medallion Architecture (Bronze, Silver, Gold)** and **Star Schema** dimensional modeling. This project consolidates raw CRM and ERP sales data into clean, analytics-ready fact and dimension views.

---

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

### Layer Breakdown
* **Bronze Layer (`SCRIPTS/bronze`):** Raw landing tables mirroring source CSV schemas (`VARCHAR` dates to prevent ingestion failures), loaded via `BULK INSERT` inside `Bronze.load_Bronze`.
* **Silver Layer (`SCRIPTS/silver`):** Cleansed, deduplicated, and strongly typed tables (`DATE`, `DECIMAL(18,2)`) with `dwh_create_date` audit metadata, loaded via `Silver.load_Silver`.
* **Gold Layer (`SCRIPTS/gold`):** Business-ready Star Schema views (`gold.dim_customers`, `gold.dim_products`, `gold.fact_sales`) with surrogate keys generated via `ROW_NUMBER()`.

---

## Star Schema Data Model

| Object Name | Type | Description | Key Columns |
| :--- | :--- | :--- | :--- |
| **`gold.dim_customers`** | Dimension | Unified customer profile enriched with ERP birthdates and country data. | `customer_key` (SK), `customer_id` (NK), `customer_number` |
| **`gold.dim_products`** | Dimension | Active product catalog enriched with ERP categories and maintenance flags. | `product_key` (SK), `product_id` (NK), `product_number` |
| **`gold.fact_sales`** | Fact | Granular order line-item transactions linked to customer and product dimensions. | `order_number`, `product_key` (FK), `customer_key` (FK) |

*(SK = Surrogate Key, NK = Natural Key, FK = Foreign Key)*

---

## Repository Structure

```text
Modern-Enterprise_Sales_DataWarehouse/
├── DATASETS/                 # Raw CRM and ERP CSV source files
├── DOCS/                     # Architecture diagrams and data catalog documentation
├── SCRIPTS/
│   ├── bronze/
│   │   ├── ddl_bronze.sql        # Create raw Bronze tables
│   │   └── proc_load_bronze.sql  # Stored procedure for BULK INSERT ingestion
│   ├── silver/
│   │   ├── ddl_silver.sql        # Create cleaned Silver tables
│   │   └── proc_load_silver.sql  # Stored procedure for ETL transformations
│   └── gold/
│       └── ddl_gold.sql          # Create Star Schema views for BI & analytics
├── TESTS/
│   └── quality_checks_silver.sql # Automated data quality & integrity checks
├── LICENSE
└── README.md
```

---

## Key ETL Transformations & Data Quality Rules

* **Deduplication:** Removes duplicate customer records in `crm_cust_info` using `ROW_NUMBER()` partitioned by `cst_id` ordered by latest `cst_create_date`.
* **Historical SCD Handling:** Calculates `prd_end_dt` in `crm_prd_info` using `LEAD()` window functions and filters active products (`prd_end_dt IS NULL`) for the Gold dimension.
* **Sales Integrity:** Automatically recalculates missing, zero, or mismatched `sls_sales` (`quantity * ABS(price)`) and derives missing unit prices safely using `NULLIF`.
* **Cross-System Standardization:** Harmonizes gender (`Female`, `Male`, `n/a`), marital status (`Married`, `Single`, `n/a`), country names (`Germany`, `United States`), and strips prefixes/hyphens (`NAS`, `-`) so CRM and ERP keys join cleanly.
* **Validation Suite:** Includes post-load SQL checks in `TESTS/quality_checks_silver.sql` verifying primary key uniqueness, whitespace trimming, valid date ranges, and financial math accuracy.


---

## How to Run This Project

1. **Prerequisites:** Install **SQL Server** (2019 or later) and **SQL Server Management Studio (SSMS)** or Azure Data Studio.
2. **Create Database & Schemas:** Create a target database (e.g., `DataWarehouse`) along with `bronze`, `silver`, and `gold` schemas.
3. **Update File Paths:** In `SCRIPTS/bronze/proc_load_bronze.sql`, update the `FROM '...'` paths in the `BULK INSERT` statements to match the local path of your `DATASETS/` folder.
4. **Execute Scripts in Order:**
   1. Run `SCRIPTS/bronze/ddl_bronze.sql`
   2. Run `SCRIPTS/bronze/proc_load_bronze.sql` and execute `EXEC Bronze.load_Bronze;`
   3. Run `SCRIPTS/silver/ddl_silver.sql`
   4. Run `SCRIPTS/silver/proc_load_silver.sql` and execute `EXEC Silver.load_Silver;`
   5. Run `TESTS/quality_checks_silver.sql` to verify zero data quality errors.
   6. Run `SCRIPTS/gold/ddl_gold.sql` to deploy the Star Schema views.

---







