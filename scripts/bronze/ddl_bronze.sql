/*
===============================================================================
Bronze Layer DDL: Raw Source Tables (bronze.*)
===============================================================================
Script Purpose:
    This script drops and recreates all raw staging tables in the 'bronze' 
    schema to mirror incoming CSV source files prior to cleansing or validation.

Layer Role:
    - Raw Ingestion Landing Zone (1:1 structural copy of source extracts).
    - No business transformations, deduplication, or foreign-key constraints applied.

Warning:
    Running this script truncates/drops existing 'bronze' tables and wipes 
    previously ingested raw records.
===============================================================================
*/
CREATE TABLE IF NOT EXISTS bronze.customers (
    customer_id INT PRIMARY KEY,
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE IF NOT EXISTS bronze.stores (
    store_id INT PRIMARY KEY,
    city VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplier_id INT PRIMARY KEY,
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS bronze.categories (
    category_id INT PRIMARY KEY,
    catgory_name VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS bronze.promotions (
    promotion_id INT PRIMARY KEY,
    discount INT
);


CREATE TABLE IF NOT EXISTS bronze.products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    price INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employee_id INT PRIMARY KEY,
    store_id INT NOT NULL,
    salary INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    store_id INT NOT NULL,
    order_date DATE,
    promotion_id INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (promotion_id) REFERENCES promotions(promotion_id)
);

CREATE TABLE IF NOT EXISTS bronze.order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    qty INT,
    price INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE IF NOT EXISTS bronze.shipments (
    shipment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE IF NOT EXISTS bronze.payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    amount INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE IF NOT EXISTS bronze.returns (
    return_id INT PRIMARY KEY,
    order_item_id INT NOT NULL,
    refund INT,
    FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id)
);

