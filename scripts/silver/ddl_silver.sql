/*
===============================================================================
Silver Layer DDL: Cleansed & Standardized Tables (silver.*)
===============================================================================
Script Purpose:
    This script drops and recreates all cleansed, typed, and standardized tables 
    in the 'silver' schema to prepare structured data for Gold dimensional modeling.

Layer Role:
    - Cleansed & Conformed Integration Layer (typed columns, enforced primary keys, 
      and standardized business entities).
    - Adds audit metadata columns (e.g., dwh_create_date) to track warehouse load lineage.

Warning:
    Running this script drops and recreates existing 'silver' tables and clears 
    all previously transformed records.
===============================================================================
*/

CREATE TABLE IF NOT EXISTS silver.customers (
    customer_id INT PRIMARY KEY,
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE IF NOT EXISTS silver.stores (
    store_id INT PRIMARY KEY,
    city VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS silver.products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    price INT NOT NULL
);

CREATE TABLE IF NOT EXISTS silver.employees (
    employee_id INT PRIMARY KEY,
    store_id INT NOT NULL,
    salary INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE IF NOT EXISTS silver.orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    store_id INT NOT NULL,
    order_date DATE,
    promotion_id INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE IF NOT EXISTS silver.order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    qty INT,
    price INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE IF NOT EXISTS silver.shipments (
    shipment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE IF NOT EXISTS silver.payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    amount INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE IF NOT EXISTS silver.returns (
    return_id INT PRIMARY KEY,
    order_item_id INT NOT NULL,
    refund INT,
    FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id)
);
