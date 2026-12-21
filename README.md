## Retail Warehouse Analytics & BI Dashboard (`retail_store`)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![SQL](https://img.shields.io/badge/SQL-Data%20Warehouse-blue.svg)](scripts)
[![Tableau](https://img.shields.io/badge/BI-Tableau-orange.svg)](https://public.tableau.com/app/profile/afroj.khan/viz/RetailWarehouseProject/Dashboard2?publish=yes)

**Interactive Dashboard:** [View Retail Warehouse Dashboard on Tableau Public](https://public.tableau.com/app/profile/afroj.khan/viz/RetailWarehouseProject/Dashboard2?publish=yes)

An end-to-end **SQL Data Warehouse & Business Intelligence** project built on a **Medallion Architecture (`Bronze → Silver → Gold`)** and connected to a **Tableau Dashboard** to monitor retail sales performance, promotion effectiveness, customer retention, product return leakage, fulfillment operations, and order-to-cash reconciliation.

---

## Table of Contents
- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Data Warehouse Layers & Model](#data-warehouse-layers--model)
- [Business & Analytical Queries (Q1–Q15)](#business--analytical-queries-q1q15)
- [Dashboard Preview](#dashboard-preview)
- [How to Run](#how-to-run)
- [Documentation & Testing](#documentation--testing)
- [License](#license)

---

## Dashboard Preview
![Retail Warehouse Analytics Dashboard Preview](assets/Retail_Store%20Dashboard.png)

---

## Project Overview

Retail operations generate interconnected data across customers, stores, products, employees, orders, order line items, payments, shipments, returns, and promotions. Without clear grain alignment and reconciliation checks, reporting easily suffers from double-counted revenue, hidden return losses, and unflagged unpaid orders.

This project provides:
- A **3-layer SQL Data Warehouse (`bronze`, `silver`, `gold`)** with DDL and full-refresh ETL scripts.
- **Automated SQL data quality test suites** for both the Silver and Gold layers.
- **A star schema (`dim_*`, `fact_*`) and semantic BI views (`vw_*`)** tailored for reporting and reconciliation.
- **15 structured business and analytical SQL queries (`Q1–Q15`)** covering commercial performance, returns, customer cohorts, fulfillment bottlenecks, and payment reconciliation.
- **An interactive Tableau dashboard** built directly on the Gold reporting layer.

---

## Architecture

```text
[Raw CSV Datasets]
        │
        ▼
┌─────────────────┐
│  BRONZE LAYER   │  Raw 1:1 staging tables (ddl_bronze.sql, load_bronze.sql)
└────────┬────────┘
         │  Trim, type-cast, standardize text/codes, deduplicate keys
         ▼
┌─────────────────┐
│  SILVER LAYER   │  Cleansed & conformed entities (ddl_silver.sql, load_silver.sql)
└────────┬────────┘  Validated via tests/quality_checks_silver.sql
         │  Star schema modeling + grain alignment
         ▼
┌─────────────────┐
│   GOLD LAYER    │  Dimensions (dim_*), Facts (fact_*), & Semantic Views (vw_*)
└────────┬────────┘  Validated via tests/quality_checks_gold.sql
         │
         ├─────────────────────────────┐
         ▼                             ▼
[SQL Business Analytics]      [Tableau BI Dashboard]
 15 Queries (Q1–Q15)           Sales, Returns, Fulfillment & Reconciliation
retail-warehouse-analytics-dashboard/
├── datasets/                                # Source CSV extracts for retail_store
├── docs/
│   ├── data_catalog.md                      # Gold layer schema, grain, and column definitions
│   └── naming_conventions.md                # Naming standards across schemas, tables, keys & views
├── scripts/
│   ├── bronze/
│   │   ├── ddl_bronze.sql                   # Raw staging table definitions (bronze.*)
│   │   └── load_bronze.sql                  # Bulk CSV ingestion into bronze.*
│   ├── silver/
│   │   ├── ddl_silver.sql                   # Cleansed & typed table definitions (silver.*)
│   │   └── load_silver.sql                  # ETL cleansing & standardization into silver.*
│   ├── gold/
│   │   ├── ddl_gold.sql                     # Star schema dimension & fact DDL (gold.*)
│   │   ├── load_gold.sql                    # Dimension & fact ETL transformations
│   │   └── ddl_gold_view.sql                # Semantic reporting views (gold.vw_*)
│   ├── gold_report/
│   │   ├── gold.sales_performance.sql       # Sales, discount, and regional revenue reporting
│   │   ├── gold.customer_360.sql            # Customer order frequency & lifetime spend
│   │   ├── gold.fulfillment_operations.sql  # Shipment pipeline & delivery metrics
│   │   ├── gold.payments_reconciliation.sql # Order-to-cash settlement & balance due tracking
│   │   └── gold.product_returns_analysis.sql# Product/category return rates & refund losses
│   ├── EDA_exploration.sql                  # 15 structured business & analytical queries (Q1–Q15)
│   └── init_database.sql                    # Database and schema initialization script
├── tests/
│   ├── quality_checks_silver.sql            # Null, whitespace, casing, duplicate, range & FK checks
│   └── quality_checks_gold.sql              # Star schema key, orphan & Silver-to-Gold reconciliation checks
├── LICENSE                                  # MIT License
└── README.md                                # Project documentation
```
## About Me

Hi, I'm **Afroj Ahmad Khan**, an aspiring Data Analyst who enjoys building data pipelines, writing performant SQL, and turning data into business insights.

This project is part of my portfolio, showcasing the SQL skills essential for data analyst roles. 
