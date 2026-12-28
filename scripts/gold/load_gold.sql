/*
===============================================================================
Gold Layer Transformation: Populate Dimension & Fact Tables (gold.*)
===============================================================================
Script Purpose:
    This script transforms and loads cleansed records from the 'silver' schema 
    into the 'gold' star schema dimension and fact tables.

Transformation Actions:
    - Truncates target gold tables for idempotent full-refresh loads.
    - Generates surrogate keys and resolves foreign-key lookups across dimensions.
    - Computes derived business metrics (e.g., net revenue, balance due, SLA flags) 
      and populates core fact tables.
===============================================================================
*/
USE DataWarehouse;

SET FOREIGN_KEY_CHECKS = 0;
-------------------------------------------------------------------------------
--1. INSERTING INTO TABLE gold.dim_customers
-------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.dim_customers' AS status;
TRUNCATE TABLE gold.dim_customers;

SELECT 'Inserting Data Into: gold.dim_customers' AS status;
INSERT INTO gold.dim_customers (customer_id, city, signup_date)
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(city) AS city,
    signup_date
FROM silver.customers;

-------------------------------------------------------------------------------
--2. INSERTING INTO TABLE gold.dim_stores
--------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.dim_stores' AS status;
TRUNCATE TABLE gold.dim_stores;

SELECT 'Inserting Data Into: gold.dim_stores' AS status;
INSERT INTO gold.dim_stores (store_id, city)
SELECT
    TRIM(store_id) AS store_id,
    TRIM(city) AS city
FROM silver.stores;

---------------------------------------------------------------------------------
--3. INSERTING INTO TABLE gold.dim_products
---------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.dim_products' AS status;
TRUNCATE TABLE gold.dim_products;

SELECT 'Inserting Data Into: gold.dim_products' AS status;
INSERT INTO gold.dim_products (product_id, category_id , supplier_id, price)
SELECT
    TRIM(product_id) AS product_id,
    TRIM(category_id) AS category_id,
    TRIM(supplier_id) AS supplier_id,
    TRIM(price) AS price
FROM silver.products;

----------------------------------------------------------------------------------
--4. INSERTING INTO TABLE gold.dim_employees
----------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.dim_employees' AS status;
TRUNCATE TABLE gold.dim_employees;

SELECT 'Inserting Data Into: gold.dim_employees' AS status;
INSERT INTO gold.dim_employees (employee_id, store_id , salary)
SELECT
    TRIM(employee_id) AS employee_id,
    TRIM(store_id) AS store_id,
    TRIM(salary) AS salary
FROM silver.employees;

-----------------------------------------------------------------------------------------
--5.Inserting into gold.fact_sales
-----------------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.fact_sales' AS status;
TRUNCATE TABLE gold.fact_sales;

SELECT 'Inserting Data Into: gold.fact_sales' AS status;
INSERT INTO gold.fact_sales (order_item_id, order_id, customer_id, product_id, store_id, order_date,quantity,unit_price,promotion_id)
SELECT
    oi.order_item_id ,
    o.order_id,
    o.customer_id,
    oi.product_id,
    o.store_id,
    o.order_date,
    oi.qty,
    oi.price,
    o.promotion_id
FROM silver.order_items oi join silver.orders o on
oi.order_id = o.order_id;

-----------------------------------------------------------------------------------------------------------
--6. Inserting into gold.fact_shipments
-----------------------------------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.fact_shipments' AS status;
TRUNCATE TABLE gold.fact_shipments;

SELECT 'Inserting Data Into: gold.fact_shipments' AS status;
INSERT INTO gold.fact_shipments (shipment_id, order_id , status)
SELECT
    shipment_id,
    order_id,
    TRIM(status) AS status
FROM silver.shipments;

---------------------------------------------------------------------------------------------------------------
-- 7. Inserting into gold.fact_payments
----------------------------------------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.fact_payments' AS status;
TRUNCATE TABLE gold.fact_payments;

SELECT 'Inserting Data Into: gold.fact_payments' AS status;
INSERT INTO gold.fact_payments (payment_id, order_id , amount)
SELECT
    payment_id,
    order_id,
    amount
FROM silver.payments;

-------------------------------------------------------------------------------------------------------------------
--8. Inserting into gold.fact_returns
-------------------------------------------------------------------------------------------------------------------

SELECT 'Truncating Table: gold.fact_returns' AS status;
TRUNCATE TABLE gold.fact_returns;

SELECT 'Inserting Data Into: gold.fact_returns' AS status;
INSERT INTO gold.fact_returns (return_id, order_item_id , refund)
SELECT
    return_id,
    order_item_id,
    refund
FROM silver.returns;

SET FOREIGN_KEY_CHECKS = 1;
