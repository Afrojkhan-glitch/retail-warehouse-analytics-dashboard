# Retail Warehouse Analytics & BI Dashboard

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![SQL](https://img.shields.io/badge/SQL-MySQL-blue.svg)](scripts)
[![Tableau](https://img.shields.io/badge/BI-Tableau-orange.svg)](https://public.tableau.com/app/profile/afroj.khan/viz/RetailWarehouseProject/Dashboard2?publish=yes)

**Live dashboard:** [View on Tableau Public](https://public.tableau.com/app/profile/afroj.khan/viz/RetailWarehouseProject/Dashboard2?publish=yes)

An end-to-end **SQL data warehouse and BI project**. Twelve raw CSV tables (300,000 orders, 600,000 order items, 50,000 customers) are cleaned through a **Bronze → Silver → Gold** pipeline in MySQL, tested with SQL quality checks, and shown in a Tableau dashboard for sales, returns, delivery and payments.

![Dashboard preview](assets/Retail_store%20Dashboard.png)

---

## Business Problem

A retailer has data spread over customers, stores, products, orders, payments, shipments, returns and promotions. Without clean data, reports double-count revenue, hide return losses and miss unpaid orders. This project builds one trusted data model and answers questions on:

- Which stores and cities earn the most?
- How many shipments are late?
- How much money is returned or unpaid?
- Do the payments match the orders?

## Key Findings

| # | Finding |
|---|---------|
| 1 | **Store revenue is uneven.** Total net revenue is **₹3.76B** from 259,233 orders and 49,751 customers. Mumbai leads with ₹1.17B, then Pune ₹1.02B, Delhi ₹0.79B and Bangalore ₹0.78B. Mumbai earns about 50% more than Bangalore. |
| 2 | **Customer spending is even across cities** (₹928M to ₹955M per customer city), so the gap between stores does not come from where customers live. |
| 3 | **One in three shipments is late.** The late shipment rate is **33.32%**. Shipped (86.71K), late (86.38K) and delivered (86.15K) are almost equal. |
| 4 | **Payments do not reconcile with orders.** Underpaid orders total ₹1.60B and overpaid orders −₹0.63B. Almost no orders are fully matched (₹0.00B). The balance due is ₹1.22B. |
| 5 | **Refunds total ₹75.96M**, and the dashboard lists the top 7 products by refund value (the largest is about ₹34K). |
| 6 | **Data quality check.** 13.6% of orders (40,767) have no order items. They carry no sales value, so they are excluded from revenue. |

## Architecture

```text
[Raw CSV files]
      │
      ▼
 BRONZE   raw 1:1 staging tables
      │    trim, cast types, standardize text, remove duplicates
      ▼
 SILVER   cleaned and conformed tables      ← quality_checks_silver.sql
      │    star schema modeling
      ▼
 GOLD     dim_*, fact_* tables and vw_* reporting views   ← quality_checks_gold.sql
      │
      ├──► 15 business SQL queries (Q1–Q15)
      └──► Tableau dashboard
```

## Dataset

| Table | Rows | Table | Rows |
|-------|------|-------|------|
| orders | 300,000 | order_items | 600,000 |
| payments | 300,000 | shipments | 300,000 |
| customers | 50,000 | returns | 30,000 |
| products | 10,000 | employees | 1,000 |
| suppliers | 200 | stores | 100 |
| promotions | 50 | categories | 30 |

> **Note:** 40,767 of the 300,000 orders (13.6%) have no order items, so they carry no sales value. The Gold layer and the dashboard use the remaining **259,233** orders.

## Business Questions (Q1–Q15)

All queries are in `scripts/EDA_exploration.sql`.

- **Sales and promotions (Q1–Q3):** store and city ranking, monthly seasonality, promotion effect on margin
- **Returns (Q4–Q6):** products with the highest refund loss, return rate by category, return exposure by store
- **Customers (Q7–Q9, Q13):** revenue concentration (Pareto), one-time vs repeat buyers, high-value customer return risk, cohort retention
- **Payments and operations (Q10–Q12, Q14–Q15):** unpaid and underpaid cash by store, fulfillment bottlenecks, payment audit

## Data Quality Tests

- `tests/quality_checks_silver.sql`: nulls, blank values, casing, duplicates, ranges and foreign keys
- `tests/quality_checks_gold.sql`: star schema keys, orphan records and Silver-to-Gold reconciliation

## Repository Structure

```text
retail-warehouse-analytics-dashboard/
├── assets/                        # Dashboard screenshot and background
├── datasets/                      # 12 source CSV files
├── docs/
│   ├── data_catalog.md            # Gold layer tables, grain and columns
│   └── naming_conventions.md
├── scripts/
│   ├── init_database.sql          # Creates database and schemas
│   ├── bronze/                    # ddl_bronze.sql, load_bronze.sql
│   ├── silver/                    # ddl_silver.sql, load_silver.sql
│   ├── gold/                      # ddl_gold.sql, load_gold.sql
│   ├── gold_report/               # Reporting views (sales, customers, fulfillment, payments, returns)
│   └── EDA_exploration.sql        # Business queries Q1–Q15
├── tests/                         # Silver and Gold quality checks
├── LICENSE
└── README.md
```

## How to Run

**Requirements:** MySQL 8 with `local_infile` enabled.

1. Run `scripts/init_database.sql` to create the database and the `bronze`, `silver` and `gold` schemas.
2. Run `scripts/bronze/ddl_bronze.sql`.
3. From the repository folder, run `mysql --local-infile=1 -u root -p < scripts/bronze/load_bronze.sql`. The script reads the CSV files from the `datasets/` folder.
4. Run `scripts/silver/ddl_silver.sql`, then `load_silver.sql`.
5. Run `tests/quality_checks_silver.sql` and check the results.
6. Run `scripts/gold/ddl_gold.sql`, then `load_gold.sql`.
7. Run the five scripts in `scripts/gold_report/` to create the reporting views.
8. Run `tests/quality_checks_gold.sql`, then `scripts/EDA_exploration.sql`.

> Run `init_database.sql` on a fresh MySQL server. It fails if the `retail_store` database already exists.

## Tools

MySQL · SQL (CTEs, window functions, views) · Tableau Public · Git

## Author

**Afroj Ahmad Khan**, aspiring Data Analyst
GitHub: [Afrojkhan-glitch](https://github.com/Afrojkhan-glitch) · Email: afrojah00@gmail.com
