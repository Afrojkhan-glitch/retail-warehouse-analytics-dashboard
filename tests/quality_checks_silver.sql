/*
===============================================================================
Silver Layer Quality Checks: Data Integrity, Nulls, Keys & Referential Audit
===============================================================================
Script Purpose:
    This script runs data quality validation checks across customer, store, 
    product, employee, order, order_item, payment, return, and shipment 
    records to verify null constraints, whitespace/casing issues, invalid 
    numeric/date values, duplicate keys, and foreign-key referential integrity.

Coverage:
    - Customers & Stores (nulls, whitespace, casing, invalid placeholders, city match)
    - Products & Employees (missing/zero IDs, non-positive prices/salaries, store FKs)
    - Orders & Order Items (duplicate keys, date ranges, customer/store/product FKs)
    - Payments, Returns & Shipments (invalid IDs/amounts, status hygiene, order/item FKs)

Note:
    Read-only validation script; does not modify tables in bronze, silver, or gold.
===============================================================================
*/

-- ============================================================================
-- 1. CUSTOMERS CHECKS
-- ============================================================================

-- Check for missing customer city values
SELECT *
FROM bronze.customers
WHERE city IS NULL;

-- Check for missing signup dates
SELECT *
FROM bronze.customers
WHERE signup_date IS NULL;

-- Check for missing customer IDs
SELECT *
FROM bronze.customers
WHERE customer_id IS NULL;

-- Check for leading or trailing whitespace in signup_date
SELECT *
FROM bronze.customers
WHERE TRIM(CAST(signup_date AS CHAR)) != CAST(signup_date AS CHAR);

-- Inspect distinct customer cities
SELECT
    city,
    COUNT(*) AS customer_rows
FROM bronze.customers
GROUP BY city
ORDER BY city;

-- Check for placeholder or invalid city strings
SELECT *
FROM bronze.customers
WHERE LOWER(TRIM(city)) IN ('unknown', 'n/a', 'na', 'none', 'null', '-', '?');

-- ============================================================================
-- 2. STORES CHECKS & CUSTOMER-STORE CITY ALIGNMENT
-- ============================================================================

-- Check for leading or trailing whitespace in store city
SELECT *
FROM bronze.stores
WHERE city != TRIM(city);

-- Check if store city is not uppercase
SELECT *
FROM bronze.stores
WHERE city != UPPER(city);

-- Inspect distinct store cities
SELECT DISTINCT city
FROM bronze.stores
ORDER BY city;

-- Check for missing store city values
SELECT *
FROM bronze.stores
WHERE city IS NULL;

-- Check match count between silver.customers and bronze.stores on trimmed city
SELECT COUNT(*) AS matched_customer_store_rows
FROM silver.customers AS sc
LEFT JOIN bronze.stores AS bs
    ON TRIM(bs.city) = TRIM(sc.city);

-- ============================================================================
-- 3. PRODUCTS CHECKS
-- ============================================================================

-- Inspect raw product rows and schema
SELECT *
FROM bronze.products;

DESCRIBE bronze.products;

-- Check for zero or NULL product_id
SELECT *
FROM bronze.products
WHERE product_id = 0
   OR product_id IS NULL;

-- Check for zero or NULL category_id
SELECT *
FROM bronze.products
WHERE category_id = 0
   OR category_id IS NULL;

-- Check for zero or NULL supplier_id
SELECT *
FROM bronze.products
WHERE supplier_id = 0
   OR supplier_id IS NULL;

-- Check for non-positive or NULL product prices
SELECT *
FROM bronze.products
WHERE price <= 0
   OR price IS NULL;

-- Check for duplicate product_id keys
SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM bronze.products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- ============================================================================
-- 4. EMPLOYEES CHECKS
-- ============================================================================

-- Inspect raw employee rows and check duplicate employee_id keys
SELECT *
FROM bronze.employees;

SELECT
    employee_id,
    COUNT(*) AS duplicate_count
FROM bronze.employees
GROUP BY employee_id
HAVING COUNT(*) > 1;

-- Check for NULL or zero employee_id
SELECT *
FROM bronze.employees
WHERE employee_id IS NULL
   OR employee_id = 0;

-- Check for NULL or zero store_id
SELECT *
FROM bronze.employees
WHERE store_id IS NULL
   OR store_id = 0;

-- Check for NULL or non-positive salary
SELECT *
FROM bronze.employees
WHERE salary IS NULL
   OR salary <= 0;

-- Check for employee records referencing non-existent silver.stores
SELECT COUNT(*) AS orphan_employee_rows
FROM bronze.employees AS be
LEFT JOIN silver.stores AS ss
    ON be.store_id = ss.store_id
WHERE ss.store_id IS NULL;

-- ============================================================================
-- 5. ORDERS CHECKS
-- ============================================================================

-- Inspect raw order rows and schema
SELECT *
FROM bronze.orders;

DESCRIBE bronze.orders;

-- Compare total order rows vs. distinct order_id count
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_order_ids
FROM bronze.orders;

-- Check for duplicate order_id values
SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM bronze.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check for NULL or blank order_id
SELECT COUNT(*) AS invalid_order_id_count
FROM bronze.orders
WHERE order_id IS NULL
   OR TRIM(CAST(order_id AS CHAR)) = '';

-- Check min and max order_date boundaries
SELECT
    MIN(order_date) AS min_order_date,
    MAX(order_date) AS max_order_date
FROM bronze.orders;

-- Check for orders with missing customer match in silver.customers
SELECT COUNT(*) AS orphan_order_customer_count
FROM bronze.orders AS bo
LEFT JOIN silver.customers AS sc
    ON bo.customer_id = sc.customer_id
WHERE sc.customer_id IS NULL;

-- Check for orders with missing store match in silver.stores
SELECT COUNT(*) AS orphan_order_store_count
FROM bronze.orders AS bo
LEFT JOIN silver.stores AS ss
    ON bo.store_id = ss.store_id
WHERE ss.store_id IS NULL;

-- ============================================================================
-- 6. ORDER ITEMS CHECKS
-- ============================================================================

-- Inspect raw order_items rows and schema
SELECT *
FROM bronze.order_items;

DESCRIBE bronze.order_items;

-- Compare total rows vs. distinct order_item_id count
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_item_id) AS distinct_order_item_ids
FROM bronze.order_items;

-- Check for NULL or non-positive keys, quantities, and prices
SELECT *
FROM bronze.order_items
WHERE order_item_id IS NULL OR order_item_id <= 0
   OR order_id IS NULL      OR order_id <= 0
   OR product_id IS NULL    OR product_id <= 0
   OR qty IS NULL           OR qty <= 0
   OR price IS NULL         OR price <= 0;

-- Check numeric ranges for qty and price
SELECT
    MIN(qty) AS min_qty,
    MAX(qty) AS max_qty,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM bronze.order_items;

-- Check for order items referencing missing silver.orders
SELECT COUNT(*) AS orphan_item_order_count
FROM bronze.order_items AS boi
LEFT JOIN silver.orders AS so
    ON boi.order_id = so.order_id
WHERE so.order_id IS NULL;

-- Check for order items referencing missing silver.products
SELECT COUNT(*) AS orphan_item_product_count
FROM bronze.order_items AS boi
LEFT JOIN silver.products AS sp
    ON boi.product_id = sp.product_id
WHERE sp.product_id IS NULL;

-- ============================================================================
-- 7. PAYMENTS CHECKS
-- ============================================================================

-- Inspect raw payments rows
SELECT *
FROM bronze.payments;

-- Compare total rows vs. distinct payment_id count
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT payment_id) AS distinct_payment_ids
FROM bronze.payments;

-- Check for NULL or non-positive payment_id, order_id, or amount
SELECT COUNT(*) AS invalid_payment_rows
FROM bronze.payments
WHERE payment_id IS NULL OR payment_id <= 0
   OR order_id IS NULL   OR order_id <= 0
   OR amount IS NULL     OR amount <= 0;

-- Check for payments referencing missing silver.orders
SELECT COUNT(*) AS orphan_payment_order_count
FROM bronze.payments AS bp
LEFT JOIN silver.orders AS so
    ON bp.order_id = so.order_id
WHERE so.order_id IS NULL;

-- ============================================================================
-- 8. RETURNS CHECKS
-- ============================================================================

-- Inspect raw returns rows
SELECT *
FROM bronze.returns;

-- Compare total rows vs. distinct return_id count
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT return_id) AS distinct_return_ids
FROM bronze.returns;

-- Check for NULL or non-positive return_id, order_item_id, or refund
SELECT COUNT(*) AS invalid_return_rows
FROM bronze.returns
WHERE return_id IS NULL     OR return_id <= 0
   OR order_item_id IS NULL OR order_item_id <= 0
   OR refund IS NULL        OR refund <= 0;

-- Check refund amount range
SELECT
    MIN(refund) AS min_refund,
    MAX(refund) AS max_refund
FROM bronze.returns;

-- Check for returns referencing missing or invalid silver.order_items
SELECT COUNT(*) AS orphan_return_item_count
FROM bronze.returns AS br
LEFT JOIN silver.order_items AS soi
    ON br.order_item_id = soi.order_item_id
WHERE soi.order_item_id IS NULL
   OR soi.order_item_id <= 0;

-- ============================================================================
-- 9. SHIPMENTS CHECKS
-- ============================================================================

-- Inspect raw shipments rows
SELECT *
FROM bronze.shipments;

-- Compare total rows vs. distinct shipment_id count
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT shipment_id) AS distinct_shipment_ids
FROM bronze.shipments;

-- Check for NULL or non-positive shipment_id or order_id
SELECT COUNT(*) AS invalid_shipment_ids
FROM bronze.shipments
WHERE shipment_id IS NULL OR shipment_id <= 0
   OR order_id IS NULL    OR order_id <= 0;

-- Inspect distinct shipment statuses and check for whitespace or NULL/empty status
SELECT DISTINCT status
FROM bronze.shipments
ORDER BY status;

SELECT COUNT(*) AS whitespace_shipment_status_count
FROM bronze.shipments
WHERE status != TRIM(status);

SELECT COUNT(*) AS missing_shipment_status_count
FROM bronze.shipments
WHERE status IS NULL
   OR TRIM(status) = '';

-- Check for shipments referencing missing silver.orders
SELECT COUNT(*) AS orphan_shipment_order_count
FROM bronze.shipments AS bs
LEFT JOIN silver.orders AS so
    ON bs.order_id = so.order_id
WHERE so.order_id IS NULL;
