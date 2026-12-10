/*
===============================================================================
Gold Layer DDL: Star Schema Dimension & Fact Tables (gold.*)
===============================================================================
Script Purpose:
    This script drops and recreates all analytical dimension (dim_*) and 
    fact (fact_*) tables in the 'gold' schema to establish a star schema 
    optimized for business intelligence and executive reporting.

Layer Role:
    - Analytics-Ready Dimensional Model (surrogate keys, conformed dimensions, 
      and business-aligned fact tables).
    - Enforces grain clarity across orders, payments, shipments, and returns.

Warning:
    Running this script drops and recreates existing 'gold' tables and wipes 
    all previously loaded analytical records.
===============================================================================
*/
CREATE TABLE IF NOT EXISTS gold.dim_customers (
    customer_id INT PRIMARY KEY,
    city VARCHAR(50),
    signup_date DATE
);
CREATE TABLE IF NOT EXISTS gold.dim_stores (
    store_id INT PRIMARY KEY,
    city VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS gold.dim_products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    price INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_employees (
    employee_id INT PRIMARY KEY,
    store_id INT NOT NULL,
    salary INT,
    FOREIGN KEY (store_id) REFERENCES gold.dim_stores(store_id)
);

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

CREATE TABLE IF NOT EXISTS gold.fact_shipments (
    shipment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    INDEX idx_fact_shipments_order_id (order_id)
);

CREATE TABLE IF NOT EXISTS gold.fact_payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    amount DECIMAL(10, 2),
    INDEX idx_fact_payments_order_id (order_id)
);

CREATE TABLE IF NOT EXISTS gold.fact_returns (
    return_id INT PRIMARY KEY,
    order_item_id INT NOT NULL,
    refund DECIMAL(10, 2),
    FOREIGN KEY (order_item_id) REFERENCES gold.fact_sales(order_item_id)
);

