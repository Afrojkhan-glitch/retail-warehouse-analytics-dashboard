USE retail_store;
-- Enable local file loading for the active session
SET GLOBAL local_infile = 1;

-- ============================================================================
-- BRONZE LAYER DATA INGESTION (APPEND ONLY)
-- ============================================================================

-- Load customers
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/customers.csv'
INTO TABLE bronze.customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load stores
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/stores.csv'
INTO TABLE bronze.stores
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load suppliers
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/suppliers.csv'
INTO TABLE bronze.suppliers
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load promotions
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/promotions.csv'
INTO TABLE bronze.promotions
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Loadcategories
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/categories.csv'
INTO TABLE bronze.categories
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load products
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/products.csv'
INTO TABLE bronze.products
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load employees
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/employees.csv'
INTO TABLE bronze.employees
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load orders
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/orders.csv'
INTO TABLE bronze.orders
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load order_items
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/order_items.csv'
INTO TABLE bronze.order_items
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load shipments
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/shipments.csv'
INTO TABLE bronze.shipments
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load payments
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/payments.csv'
INTO TABLE bronze.payments
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Load returns
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/returns.csv'
INTO TABLE bronze.returns
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Disable local file loading after ingestion completes
SET GLOBAL local_infile = 0;
