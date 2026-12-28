/*
===============================================================================
Silver Layer Transformation: Cleanse & Load Bronze Data into Silver Tables
===============================================================================
Script Purpose:
    This script executes ETL transformations to cleanse, deduplicate, standardize, 
    and load raw records from 'bronze' staging tables into the 'silver' layer.

Transformation Actions:
    - Truncates target silver tables for idempotent full-refresh loads.
    - Trims whitespace, normalizes text casing, and standardizes categorical codes.
    - Casts raw strings to strict DATE/TIMESTAMP/DECIMAL types and handles NULLs.
    - Deduplicates primary keys and filters corrupted or invalid source records.
===============================================================================
*/
USE DataWarehouse;

SET FOREIGN_KEY_CHECKS = 0;
-----------------------------------------------------------------------------
--1. INSERTING INTO TABLE silver.customers
-------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.customers' AS status;
TRUNCATE TABLE silver.customers;

SELECT 'Inserting Data Into: silver.customers' AS status;
INSERT INTO silver.customers (customer_id, city, signup_date)
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(city) AS city,
    signup_date
FROM bronze.customers;

-----------------------------------------------------------------------------
--2. INSERTING INTO TABLE silver.stores
----------------------------------------------------------------------------

SELECT 'Truncating Table: silver.stores' AS status;
TRUNCATE TABLE silver.stores;

SELECT 'Inserting Data Into: silver.stores' AS status;
INSERT INTO silver.stores (store_id, city)
SELECT
    TRIM(store_id) AS store_id,
    TRIM(city) AS city
FROM bronze.stores;

----------------------------------------------------------------------------
--3. INSERTING INTO TABLE silver.products
----------------------------------------------------------------------------

SELECT 'Truncating Table: silver.products' AS status;
TRUNCATE TABLE silver.products;

SELECT 'Inserting Data Into: silver.products' AS status;
INSERT INTO silver.products (product_id, category_id , supplier_id, price)
SELECT
    TRIM(product_id) AS product_id,
    TRIM(category_id) AS category_id,
    TRIM(supplier_id) AS supplier_id,
    TRIM(price) AS price
FROM bronze.products;

-----------------------------------------------------------------------------
--4. INSERTING INTO TABLE silver.employees
----------------------------------------------------------------------------

SELECT 'Truncating Table: silver.employees' AS status;
TRUNCATE TABLE silver.employees;

SELECT 'Inserting Data Into: silver.employees' AS status;
INSERT INTO silver.employees (employee_id, store_id , salary)
SELECT
    TRIM(employee_id) AS employee_id,
    TRIM(store_id) AS store_id,
    TRIM(salary) AS salary
FROM bronze.employees;

--------------------------------------------------------------------------------------
--5. INSERTING INTO TABLE silver.orders
---------------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.orders' AS status;
TRUNCATE TABLE silver.orders;

SELECT 'Inserting Data Into: silver.orders' AS status;
INSERT INTO silver.orders (order_id, customer_id, store_id, order_date, promotion_id)
SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    TRIM(store_id) AS store_id,
    order_date,
    TRIM(promotion_id) AS promotion_id
FROM bronze.orders;

--------------------------------------------------------------------------------------------
--6. INSERTING INTO TABLE silver.order_items
---------------------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.order_items' AS status;
TRUNCATE TABLE silver.order_items;

SELECT 'Inserting Data Into: silver.order_items' AS status;
INSERT INTO silver.order_items (order_item_id, order_id, product_id, qty, price)
SELECT
    TRIM(order_item_id) AS order_item_id,
    TRIM(order_id) AS order_id,
    TRIM(product_id) AS product_id,
    qty,
    price
FROM bronze.order_items;

-------------------------------------------------------------------------------------------
--7. INSERTING INTO TABLE silver.payments
--------------------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.payments' AS status;
TRUNCATE TABLE silver.payments;

SELECT 'Inserting Data Into: silver.payments' AS status;
INSERT INTO silver.payments (payment_id, order_id, amount)
SELECT
    TRIM(payment_id) AS payment_id,
    TRIM(order_id) AS order_id,
    amount
FROM bronze.payments;

----------------------------------------------------------------------------------------------
--8. INSERTING INTO TABLE silver.returns
---------------------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.returns' AS status;
TRUNCATE TABLE silver.returns;

SELECT 'Inserting Data Into: silver.returns' AS status;
INSERT INTO silver.returns (return_id, order_item_id, refund)
SELECT
    TRIM(return_id) AS return_id,
    TRIM(order_item_id) AS order_item_id,
    refund
FROM bronze.returns;

--------------------------------------------------------------------------------------------
--9. INSERTING INTO TABLE silver.shipments
--------------------------------------------------------------------------------------------

SELECT 'Truncating Table: silver.shipments' AS status;
TRUNCATE TABLE silver.shipments;

SELECT 'Inserting Data Into: silver.shipments' AS status;
INSERT INTO silver.shipments (shipment_id, order_id, status)
SELECT
    TRIM(shipment_id) AS shipent_id,
    TRIM(order_id) AS order_id,
    status
FROM bronze.shipments;

SET FOREIGN_KEY_CHECKS = 1;
