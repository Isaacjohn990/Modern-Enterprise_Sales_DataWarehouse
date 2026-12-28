# 🏢 Modern Enterprise Sales Data Warehouse (SQL Server)
### Unifying CRM + ERP into One Clean Star Schema — Medallion ETL with SCD, Key Standardization & Data Quality Checks

> Unifying messy CRM + ERP sources into one clean, analytics-ready Star Schema.
> 18,484 customers matched across 3 different key formats. 15 sales errors fixed. 61 gender conflicts resolved.

An end-to-end enterprise Data Warehouse and ETL pipeline built with **Microsoft SQL Server (T-SQL)** using the **Medallion Architecture (Bronze, Silver, Gold)** and **Star Schema** dimensional modeling.

This project consolidates messy, raw CRM and ERP sales data into one clean, analytics-ready source of truth for business reporting.

---
## 📊 What Business Problem Does This Solve?

CRM has sales. ERP has customers and products. Alone, neither can answer business questions.

- CRM customer IDs don't match ERP customer IDs.
-  Product prices are missing. Sales amounts are wrong.
-  Dates are in different formats.
-  Gender is missing in 25% of CRM rows.


This Warehouse fixes that.

**Business Questions This Answers:**

- What are the total Sales, total Orders, and total Customers?
- Which product category drives the most revenue?
- Who are our Top 10 customers by lifetime sales?
- How do sales trend by Year / Month?
- Which country generates the most sales?
- Which products are discontinued but still selling?

Note: 60,398 s the number of orderline items in `fact_sales`. Quantity is 1 on almost every line, which is why total quantity sold is only slightly higher.

---

### 📈 Key Metrics (From Gold Layer)

| Metric | Value |
| :--- | :--- |
| **Total Sales** | $29,356,250 |
| **Total Orders** | 60,398 |
| **Total Customers** | 18,484 |
| **Total Products** | 295 |
| **Total Quantity Sold** | 60,423 |


---

## 📊 Sales Performance Dashboard

Built in Power BI on top of the Gold layer (`gold.fact_sales`, `gold.dim_customers`, `gold.dim_products`).

![Sales Performance Dashboard] <img width="461" height="327" alt="Sales Performance dashboard" src="https://github.com/user-attachments/assets/916ed6a2-7aa3-419e-b066-35314efec5de" />

### What the dashboard shows

- **Total Sales:** $29.36M
- **Total Orders:** 60,398
- **Total Customers:** 18,484
- **Total Products:** 295
- **Total Quantity Sold:** 60,423

### Key insights
- Bikes are the main revenue driver, contributing the majority of total sales.
- The United States is the top country by sales, followed by Australia.
- Sales trend shows strong growth in 2013, with a peak in monthly sales.
- Top customers are identified by lifetime sales for retention and upsell targeting.

### How it connects to the warehouse

Power BI connects directly to the Gold views. No cleaning is done in Power BI.
All deduplication, key standardization, sales recalculation, and SCD handling happens in Silver and Gold, so the dashboard stays fast and consistent.


## 📂 Source Data Profile - What I Actually Found

I profiled all 6 source files before building. Total raw data: **79,289 CRM rows + 37,005 ERP rows.**

| Source | File | Rows | Key Issue Found |
| :--- | :--- | :--- | :--- |
| **CRM** | `cust_info.csv` | 18,494 | 15 duplicate IDs, 4,578 missing gender, 4 blank IDs |
| **CRM** | `prd_info.csv` | 397 | 179 rows share same key = SCD history, not duplicates |
| **CRM** | `sales_details.csv` | 60,398 | 15 rows where sales != qty * price, 19 invalid dates |
| **ERP** | `CUST_AZ12.csv` | 18,484 | 11 future birthdates (e.g. 2050), 1,472 missing gender |
| **ERP** | `LOC_A101.csv` | 18,484 | US / USA / United States = same country, 3 names |
| **ERP** | `PX_CAT_G1V2.csv` | 37 | Clean - 0 nulls, 0 duplicates |

---


# Architecture Overview

The warehouse follows a three-layer Medallion Architecture to progressively ingest, clean, and model enterprise data:


```text
+-------------------+       +-------------------+       +-------------------+       +-------------------+
|   Source Systems  |       |   Bronze Layer    |       |   Silver Layer    |       |    Gold Layer     |
|  (CRM & ERP CSVs) | ----> |  (Raw Ingestion)  | ----> | (Cleaned & Typed) | ----> |  (Star Schema)    |
+-------------------+       +-------------------+       +-------------------+       +-------------------+
    - cust_info.csv             • crm_cust_info           • Deduplicated keys         • dim_customers
    - prd_info.csv              • crm_prd_info            • Parsed DATE columns       • dim_products
    - sales_details.csv         • crm_sales_info          • Recalculated sales        • fact_sales
    - CUST_AZ12.csv             • erp_cust_AZ12           • Standardized codes
    - LOC_A101.csv              • erp_loc_a101            • Audit timestamps
    - PX_CAT_G1V2.csv           • erp_px_cat_g1v2
```

### Why Medallion?
CRM and ERP have different formats, duplicate keys, and dirty dates. 
Bronze preserves the raw truth so we never lose data. Silver fixes it once. Gold gives BI one clean Star Schema to query. If Silver logic changes, we can rebuild from Bronze without re-ingesting.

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

## Key ETL Transformations & Data Quality Rules

* **Deduplication:** Removes duplicate customer records in `crm_cust_info` using `ROW_NUMBER()` partitioned by `cst_id` ordered by latest `cst_create_date`.
* **Historical SCD Handling:** Calculates `prd_end_dt` in `crm_prd_info` using `LEAD()` window functions and filters active products (`prd_end_dt IS NULL`) for the Gold dimension.
* **Sales Integrity:** Automatically recalculates missing, zero, or mismatched `sls_sales` (`quantity * ABS(price)`) and derives missing unit prices safely using `NULLIF`.
* **Cross-System Standardization:** Harmonizes gender (`Female`, `Male`, `n/a`), marital status (`Married`, `Single`, `n/a`), country names (`Germany`, `United States`), and strips prefixes/hyphens (`NAS`, `-`) so CRM and ERP keys join cleanly.
* **Validation Suite:** Includes post-load SQL checks in `TESTS/quality_checks_silver.sql` verifying primary key uniqueness, whitespace trimming, valid date ranges, and financial math accuracy.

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

## Tech Stack

- **Database:** Microsoft SQL Server
- **Language:** T-SQL
- **Archutecture:**Medallion (Bronze, Silver, Gold)
- **Modeling:** Star Schema, Surrogate Keys, SCD history handling
- **ETL:** Stored Procedures, BULK INSERT, Window Function.







