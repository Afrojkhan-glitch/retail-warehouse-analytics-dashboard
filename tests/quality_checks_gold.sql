/*
===============================================================================
Gold Layer DDL & ETL Load: Star Schema Dimensions & Facts (gold.*)
===============================================================================
Script Purpose:
    Defines and populates the Gold layer dimensional model for the retail_store
    data warehouse from cleansed Silver tables (silver.*).

Tables Created & Loaded:
    - Dimensions:
        * gold.dim_customers (customer_id PK)
        * gold.dim_stores (store_id PK)
        * gold.dim_products (product_id PK)
        * gold.dim_employees (employee_id PK -> dim_stores.store_id FK)
    - Facts:
        * gold.fact_sales (order_item_id PK; joins silver.order_items & silver.orders)
        * gold.fact_shipments (shipment_id PK; indexed on order_id)
        * gold.fact_payments (payment_id PK; indexed on order_id)
        * gold.fact_returns (return_id PK -> fact_sales.order_item_id FK)

Load Strategy:
    - Idempotent full-refresh pattern using TRUNCATE + INSERT ... SELECT.
    - Temporarily toggles FOREIGN_KEY_CHECKS around truncates/inserts where needed.
===============================================================================
*/

-- ============================================================================
-- 1. DIMENSION TABLES
-- ============================================================================

-- Customer dimension (grain: 1 row per customer_id)
CREATE TABLE IF NOT EXISTS gold.dim_customers (
    customer_id INT PRIMARY KEY,
    city VARCHAR(50),
    signup_date DATE
);

-- Store dimension (grain: 1 row per store_id)
CREATE TABLE IF NOT EXISTS gold.dim_stores (
    store_id INT PRIMARY KEY,
    city VARCHAR(50)
);

-- Product dimension (grain: 1 row per product_id)
CREATE TABLE IF NOT EXISTS gold.dim_products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    price INT NOT NULL
);

-- Employee dimension linked to store (grain: 1 row per employee_id)
CREATE TABLE IF NOT EXISTS gold.dim_employees (
    employee_id INT PRIMARY KEY,
    store_id INT NOT NULL,
    salary INT,
    FOREIGN KEY (store_id) REFERENCES gold.dim_stores(store_id)
);

-- ----------------------------------------------------------------------------
-- Load gold.dim_customers from silver.customers
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.dim_customers' AS status;
TRUNCATE TABLE gold.dim_customers;

SELECT 'Inserting Data Into: gold.dim_customers' AS status;
INSERT INTO gold.dim_customers (customer_id, city, signup_date)
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(city) AS city,
    signup_date
FROM silver.customers;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS dim_customers_count FROM gold.dim_customers;

-- ----------------------------------------------------------------------------
-- Load gold.dim_stores from silver.stores
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.dim_stores' AS status;
TRUNCATE TABLE gold.dim_stores;

SELECT 'Inserting Data Into: gold.dim_stores' AS status;
INSERT INTO gold.dim_stores (store_id, city)
SELECT
    TRIM(store_id) AS store_id,
    TRIM(city) AS city
FROM silver.stores;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS dim_stores_count FROM gold.dim_stores;

-- ----------------------------------------------------------------------------
-- Load gold.dim_products from silver.products
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.dim_products' AS status;
TRUNCATE TABLE gold.dim_products;

SELECT 'Inserting Data Into: gold.dim_products' AS status;
INSERT INTO gold.dim_products (product_id, category_id, supplier_id, price)
SELECT
    TRIM(product_id) AS product_id,
    TRIM(category_id) AS category_id,
    TRIM(supplier_id) AS supplier_id,
    TRIM(price) AS price
FROM silver.products;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS dim_products_count FROM gold.dim_products;

-- ----------------------------------------------------------------------------
-- Load gold.dim_employees from silver.employees
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.dim_employees' AS status;
TRUNCATE TABLE gold.dim_employees;

SELECT 'Inserting Data Into: gold.dim_employees' AS status;
INSERT INTO gold.dim_employees (employee_id, store_id, salary)
SELECT
    TRIM(employee_id) AS employee_id,
    TRIM(store_id) AS store_id,
    TRIM(salary) AS salary
FROM silver.employees;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS dim_employees_count FROM gold.dim_employees;

-- ============================================================================
-- 2. FACT TABLES
-- ============================================================================

-- Sales fact at order-line grain (joins silver.order_items with silver.orders)
CREATE TABLE IF NOT EXISTS gold.fact_sales (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    store_id INT NOT NULL,
    order_date DATE NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    promotion_id INT,
    FOREIGN KEY (customer_id) REFERENCES gold.dim_customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES gold.dim_products(product_id),
    FOREIGN KEY (store_id) REFERENCES gold.dim_stores(store_id)
);

-- ----------------------------------------------------------------------------
-- Load gold.fact_sales from silver.order_items and silver.orders
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.fact_sales' AS status;
TRUNCATE TABLE gold.fact_sales;

SELECT 'Inserting Data Into: gold.fact_sales' AS status;
INSERT INTO gold.fact_sales (
    order_item_id,
    order_id,
    customer_id,
    product_id,
    store_id,
    order_date,
    quantity,
    unit_price,
    promotion_id
)
SELECT
    oi.order_item_id,
    o.order_id,
    o.customer_id,
    oi.product_id,
    o.store_id,
    o.order_date,
    oi.qty,
    oi.price,
    o.promotion_id
FROM silver.order_items AS oi
JOIN silver.orders AS o
    ON oi.order_id = o.order_id;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS fact_sales_count FROM gold.fact_sales;

-- Shipments fact (tracks shipment status per shipment_id / order_id)
CREATE TABLE IF NOT EXISTS gold.fact_shipments (
    shipment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    INDEX idx_fact_shipments_order_id (order_id)
);

-- ----------------------------------------------------------------------------
-- Load gold.fact_shipments from silver.shipments
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.fact_shipments' AS status;
TRUNCATE TABLE gold.fact_shipments;

SELECT 'Inserting Data Into: gold.fact_shipments' AS status;
INSERT INTO gold.fact_shipments (shipment_id, order_id, status)
SELECT
    shipment_id,
    order_id,
    TRIM(status) AS status
FROM silver.shipments;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS fact_shipments_count FROM gold.fact_shipments;

-- Payments fact (tracks payment amounts per payment_id / order_id)
CREATE TABLE IF NOT EXISTS gold.fact_payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    amount DECIMAL(10, 2),
    INDEX idx_fact_payments_order_id (order_id)
);

-- ----------------------------------------------------------------------------
-- Load gold.fact_payments from silver.payments
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.fact_payments' AS status;
TRUNCATE TABLE gold.fact_payments;

SELECT 'Inserting Data Into: gold.fact_payments' AS status;
INSERT INTO gold.fact_payments (payment_id, order_id, amount)
SELECT
    payment_id,
    order_id,
    amount
FROM silver.payments;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS fact_payments_count FROM gold.fact_payments;

-- Returns fact linked to fact_sales line items
CREATE TABLE IF NOT EXISTS gold.fact_returns (
    return_id INT PRIMARY KEY,
    order_item_id INT NOT NULL,
    refund DECIMAL(10, 2),
    FOREIGN KEY (order_item_id) REFERENCES gold.fact_sales(order_item_id)
);

-- ----------------------------------------------------------------------------
-- Load gold.fact_returns from silver.returns
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Truncating Table: gold.fact_returns' AS status;
TRUNCATE TABLE gold.fact_returns;

SELECT 'Inserting Data Into: gold.fact_returns' AS status;
INSERT INTO gold.fact_returns (return_id, order_item_id, refund)
SELECT
    return_id,
    order_item_id,
    refund
FROM silver.returns;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) AS fact_returns_count FROM gold.fact_returns;
