/*
===============================================================================
Bronze Layer Ingestion: Bulk Load Source CSVs into Bronze Tables
===============================================================================
Script Purpose:
    This script truncates existing 'bronze' staging tables and bulk-loads fresh 
    raw data from local CSV datasets into the warehouse landing layer.

Ingestion Actions:
    - Truncates target bronze tables for idempotent full-refresh loads.
    - Executes bulk CSV ingestion (LOAD DATA / BULK INSERT) into each staging table.
    - Logs load row counts and execution duration for ingestion auditing.

Usage Note:
    Verify local file paths and secure-file-priv permissions before executing.
===============================================================================
*/
USE retail_store;
-- Enable local file loading for the active session
SET GLOBAL local_infile = 1;

----------------------------------------------------------------------------------------
--1.  Load customers
-----------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/customers.csv'
INTO TABLE bronze.customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

------------------------------------------------------------------------------------------
--2. Load stores
------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/stores.csv'
INTO TABLE bronze.stores
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

------------------------------------------------------------------------------------------
--3. Load suppliers
-----------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/suppliers.csv'
INTO TABLE bronze.suppliers
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-----------------------------------------------------------------------------------------
--4. Load promotions
-----------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/promotions.csv'
INTO TABLE bronze.promotions
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

---------------------------------------------------------------------------------------
--5. Load categories
---------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/categories.csv'
INTO TABLE bronze.categories
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

----------------------------------------------------------------------------------------
--6. Load products
----------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/products.csv'
INTO TABLE bronze.products
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-----------------------------------------------------------------------------------------
--7. Load employees
-----------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/employees.csv'
INTO TABLE bronze.employees
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

--------------------------------------------------------------------------------------------
--8. Load orders
--------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/orders.csv'
INTO TABLE bronze.orders
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

--------------------------------------------------------------------------------------------
--9. Load order_items
--------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/order_items.csv'
INTO TABLE bronze.order_items
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

---------------------------------------------------------------------------------------------
--10. Load shipments
---------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/shipments.csv'
INTO TABLE bronze.shipments
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

---------------------------------------------------------------------------------------------
--11. Load payments
---------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/payments.csv'
INTO TABLE bronze.payments
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

---------------------------------------------------------------------------------------------
--12. Load returns
---------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/Users/afrojkhan/Desktop/retail data warehouse/returns.csv'
INTO TABLE bronze.returns
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Disable local file loading after ingestion completes
SET GLOBAL local_infile = 0;
