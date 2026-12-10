# Naming Conventions — `retail_store` Data Warehouse

This document defines the standard naming rules across schemas, tables, views, columns, and loading routines for the **`retail_store`** analytics warehouse.

## Table of Contents
- [General Principles](#general-principles)
- [Schema & Object Naming](#schema--object-naming)
- [Table Naming Conventions](#table-naming-conventions)
  - [Bronze Layer Rules](#bronze-layer-rules)
  - [Silver Layer Rules](#silver-layer-rules)
  - [Gold Layer Rules](#gold-layer-rules)
  - [Category Prefix Reference](#category-prefix-reference)
- [Column Naming Conventions](#column-naming-conventions)
  - [Primary & Surrogate Keys](#primary--surrogate-keys)
  - [Technical & Audit Columns](#technical--audit-columns)
- [Views, Reports & Stored Procedures](#views-reports--stored-procedures)

---

## General Principles
- **Case & Formatting:** Use `snake_case` with lowercase letters and underscores (`_`) to separate words. Avoid camelCase, spaces, or special characters.
- **Language:** Use clear, domain-accurate English for all identifiers.
- **Avoid Reserved Words:** Never use SQL reserved keywords (`order`, `user`, `date`, `group`, `select`, `table`) as unquoted table or column names.
- **Consistency Across Layers:** Keep entity names consistent as records move from raw ingestion (`bronze`) to cleansed integration (`silver`) to dimensional analytics (`gold`).

---

## Schema & Object Naming
- **Schemas:** Use `bronze`, `silver`, and `gold` to separate raw staging, cleansed integration, and business-facing analytical objects.
- **Qualified References:** Always qualify objects with their schema name in scripts (for example, `bronze.orders`, `silver.orders`, `gold.fact_sales`, `gold.vw_sales_performance`).

---

## Table Naming Conventions

### Bronze Layer Rules
Raw landing tables mirror incoming source extracts (`CSV` / operational tables) with minimal structural renaming so lineage back to the source is immediate.

`<source>_<entity>` or `<entity>` (consistent across `ddl_bronze.sql` and `load_bronze.sql`)
- `<source>` *(optional prefix when multiple source systems exist)*: Source system or feed identifier (for example, `pos`, `erp`, `crm`, or `retail_store`).
- `<entity>`: Exact source entity name in `snake_case` (for example, `orders`, `order_items`, `payments`, `shipments`, `returns`, `customers`, `products`, `stores`, `promotions`).
- **Examples:**
  - `orders` (or `pos_orders`) → Raw order header extract.
  - `payments` → Raw payment/settlement records prior to reconciliation.

### Silver Layer Rules
Silver tables hold cleansed, typed, deduplicated, and standardized records derived from Bronze.

`<source>_<entity>` or `<entity>` under the `silver` schema
- Maintain clear entity alignment with Bronze while enforcing proper data types (`DATE`, `DECIMAL`, `INT`), trimmed strings, standardized status codes, and deduplicated keys.
- **Examples:**
  - `silver.orders` → Cleansed and deduplicated order records.
  - `silver.payments` → Standardized payment transactions with normalized amounts and statuses.

### Gold Layer Rules
Gold tables follow a dimensional star schema (`dim_*` and `fact_*`) designed for BI reporting, reconciliation, and analytical querying.

`<category>_<entity>` under the `gold` schema
- `<category>`: Role prefix (`dim` for dimensions, `fact` for transactional or snapshot facts).
- `<entity>`: Plural business entity name in `snake_case` (for example, `customers`, `products`, `stores`, `employees`, `sales`, `payments`, `shipments`, `returns`).
- **Examples:**
  - `gold.dim_customers` → Customer dimension attributes.
  - `gold.dim_products` → Product and category dimension attributes.
  - `gold.dim_stores` → Store location and regional metadata.
  - `gold.fact_sales` → Order/sales fact table at defined order or line grain.

### Category Prefix Reference

| Prefix / Pattern | Meaning | Examples in `retail_store` |
| :--- | :--- | :--- |
| `dim_` | Dimension table | `dim_customers`, `dim_products`, `dim_stores`, `dim_employees` |
| `fact_` | Fact table | `fact_sales`, `fact_payments`, `fact_shipments`, `fact_returns` |
| `vw_` | Analytical / BI semantic view | `vw_sales_performance`, `vw_payments_reconciliation`, `vw_fulfillment_operations`, `vw_customer_360`, `vw_product_returns_analysis` |
| `gold.<report_name>` | Gold report query / script | `gold.sales_performance.sql`, `gold.customer_360.sql`, `gold.fulfillment_operations.sql`, `gold.payments_reconciliation.sql`, `gold.product_returns_analysis.sql` |

---

## Column Naming Conventions

### Primary & Surrogate Keys
- **Dimension Surrogate Keys:** Use `<singular_entity>_key` (or `<table_name>_key` / `*_id` consistently across your model) to uniquely identify dimension rows without exposing raw operational quirks.
  - **Examples:** `customer_key`, `product_key`, `store_key` (or `customer_id`, `product_id`, `store_id` where already standardized across Gold/views).
- **Foreign Keys:** Match the referenced business or surrogate key name across fact and dimension tables so joins are self-documenting.

### Technical & Audit Columns
All warehouse-generated metadata columns use the `dwh_` prefix.

`dwh_<purpose>`
- `dwh_`: Reserved prefix for ETL/warehouse system metadata.
- `<purpose>`: Describes the audit attribute (such as `load_date`, `create_date`, `batch_id`, or `source_system`).
- **Examples:**
  - `dwh_create_date` → Timestamp or date when the warehouse row was created/loaded.
  - `dwh_source_system` → Identifies the originating source feed when multiple sources exist.

---

## Views, Reports & Stored Procedures

- **Semantic Views (`vw_`):** Prefix analytical views in `gold` with `vw_` followed by the business domain (`gold.vw_sales_performance`, `gold.vw_payments_reconciliation`).
- **Stored Procedures / Load Scripts:** Name layer-loading routines using `load_<layer>` (for example, `load_bronze`, `load_silver`, `load_gold`), matching your `load_bronze.sql`, `load_silver.sql`, and `load_gold.sql` scripts.
