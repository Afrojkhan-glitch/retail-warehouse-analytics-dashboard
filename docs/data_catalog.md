# Data Catalog — `retail_store` Gold Layer

## Overview
The **Gold Layer** (`gold.*`) is the business-facing dimensional and analytical layer of the **`retail_store`** warehouse. It organizes cleansed data from the Silver layer into **dimension tables (`dim_*`)**, **fact tables (`fact_*`)**, and **semantic reporting views (`vw_*`)** to support BI dashboards, financial reconciliation, fulfillment tracking, and ad-hoc business analysis.

### Grain & Key Conventions
- **Surrogate Keys:** `*_key` (`INT`) uniquely identifies rows within dimension tables.
- **Foreign Keys:** Link fact tables and reporting views to dimension/entity identifiers (`customer_key` / `customer_id`, `product_key` / `product_id`, `store_key` / `store_id`, `order_id` / `order_number`).
- **Audit Columns:** Warehouse metadata columns use the `dwh_` prefix where included.

---

## Dimension Tables

### 1. `gold.dim_customers`
**Purpose:** Stores customer master attributes, demographics, and geographic details for customer segmentation and lifetime value analysis.  
**Grain:** One row per unique customer (`customer_key` / `customer_id`).

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `customer_key` | `INT` | Surrogate key uniquely identifying each customer record in the dimension table. |
| `customer_id` | `INT` | Unique numerical identifier assigned to each customer. |
| `customer_number` | `NVARCHAR(50)` | Alphanumeric customer reference code used for tracking and lookups. |
| `first_name` | `NVARCHAR(50)` | Customer's first name. |
| `last_name` | `NVARCHAR(50)` | Customer's last name or family name. |
| `city` | `NVARCHAR(50)` | Customer's city of residence. |
| `country` | `NVARCHAR(50)` | Customer's country of residence. |
| `marital_status` | `NVARCHAR(50)` | Marital status of the customer (e.g., `Single`, `Married`). |
| `gender` | `NVARCHAR(50)` | Gender of the customer (e.g., `Male`, `Female`, `n/a`). |
| `birthdate` | `DATE` | Customer's date of birth (`YYYY-MM-DD`). |
| `create_date` | `DATE` | Date when the customer record was created in the system. |

---

### 2. `gold.dim_products`
**Purpose:** Stores product catalog attributes, category hierarchy, and base cost information.  
**Grain:** One row per unique product (`product_key` / `product_id`).

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `product_key` | `INT` | Surrogate key uniquely identifying each product record in the product dimension table. |
| `product_id` | `INT` | Unique identifier assigned to the product for internal tracking. |
| `product_number` | `NVARCHAR(50)` | Structured alphanumeric SKU/product code for inventory and catalog lookup. |
| `product_name` | `NVARCHAR(50)` | Descriptive product name including key specifications. |
| `category_id` | `NVARCHAR(50)` | Identifier for the product's high-level category. |
| `category` | `NVARCHAR(50)` | High-level product category classification. |
| `subcategory` | `NVARCHAR(50)` | Detailed sub-classification within the product category. |
| `product_line` | `NVARCHAR(50)` | Product line or series name. |
| `maintenance_required` | `NVARCHAR(50)` | Indicates whether the product requires maintenance (e.g., `Yes`, `No`). |
| `cost` | `DECIMAL(12,2)` / `INT` | Unit cost or base cost of the product. |
| `start_date` | `DATE` | Date when the product became active/available. |

---

### 3. `gold.dim_stores`
**Purpose:** Stores retail store and regional location metadata for store-level revenue, return, and reconciliation reporting.  
**Grain:** One row per store (`store_key` / `store_id`).

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `store_key` | `INT` | Surrogate key uniquely identifying each store record. |
| `store_id` | `INT` / `NVARCHAR(50)` | Unique store identifier used across sales, fulfillment, and reconciliation tables. |
| `store_name` | `NVARCHAR(100)` | Official name of the retail store or warehouse location. |
| `city` | `NVARCHAR(50)` | City where the store operates. |
| `region` | `NVARCHAR(50)` | Geographic region or zone for regional rollups. |

---

### 4. `gold.dim_employees`
**Purpose:** Stores employee master records and store assignments.  
**Grain:** One row per employee (`employee_key` / `employee_id`).

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `employee_key` | `INT` | Surrogate key uniquely identifying each employee record. |
| `employee_id` | `INT` / `NVARCHAR(50)` | Unique employee identifier. |
| `store_id` | `INT` / `NVARCHAR(50)` | Store identifier associated with the employee. |
| `role` / `department` | `NVARCHAR(50)` | Functional role or department of the employee. |

---

## Fact Tables

### 5. `gold.fact_sales`
**Purpose:** Stores transactional sales records across customers, products, and order dates.  
**Grain:** One row per sales order line item (or order transaction per your `ddl_gold.sql` definition).

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `order_number` / `order_id` | `NVARCHAR(50)` / `INT` | Unique identifier for the sales order. |
| `product_key` | `INT` | Foreign key linking to `gold.dim_products`. |
| `customer_key` | `INT` | Foreign key linking to `gold.dim_customers`. |
| `order_date` | `DATE` | Date when the order was placed. |
| `shipping_date` | `DATE` | Date when the order was shipped. |
| `due_date` | `DATE` | Date when payment for the order is due. |
| `quantity` | `INT` | Number of units ordered on the line item. |
| `price` | `DECIMAL(12,2)` / `INT` | Unit price of the product at the time of sale. |
| `sales_amount` | `DECIMAL(12,2)` / `INT` | Total monetary value for the line item (`quantity * price` before/after discounts per ETL rule). |

---

### 6. `gold.fact_payments`, `gold.fact_shipments` & `gold.fact_returns`
**Purpose:** Support payment settlement reconciliation, shipment SLA monitoring, and product return/refund tracking downstream of `fact_sales`.  
**Grain:**
- `gold.fact_payments`: One row per payment transaction / order settlement event.
- `gold.fact_shipments`: One row per shipment / fulfillment event.
- `gold.fact_returns`: One row per returned item / refund transaction.

| Table | Key Columns | Purpose |
| :--- | :--- | :--- |
| `gold.fact_payments` | `payment_id`, `order_id`, `payment_date`, `paid_amount`, `payment_status` | Tracks captured/settled payments against order billings. |
| `gold.fact_shipments` | `shipment_id`, `order_id`, `ship_date`, `delivery_date`, `fulfillment_stage` | Tracks dispatch, delivery timing, and fulfillment status. |
| `gold.fact_returns` | `return_id`, `order_id`, `product_id`, `return_date`, `returned_quantity`, `refund_amount` | Tracks returned quantities and refund outflows. |

---

## Semantic Reporting Views (`gold.vw_*`)

### 7. `gold.vw_sales_performance`
**Purpose:** Pre-joined sales reporting view powering revenue, order volume, promotion, store, and customer cohort queries.  
**Grain:** Order line / order summary record (`order_id`, `order_date`, `store_id`).

| Key Columns | Description |
| :--- | :--- |
| `order_id`,

