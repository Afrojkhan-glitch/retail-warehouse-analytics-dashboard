/*
===============================================================================
Gold Report: Sales Performance & Regional Revenue (vw_sales_performance)
===============================================================================
Script Purpose:
    This view aggregates order-level commercial metrics across time, store 
    cities, and product categories to evaluate gross sales, discounts, and 
    net revenue performance.

Grain:
    One row per order line / order summary record (order_id, order_date, store_city).

Source Layer:
    - gold.fact_orders
    - gold.dim_customers
    - gold.dim_products
    - gold.dim_stores

Key Metrics & Logic:
    - Gross Revenue: Total order value prior to promotional discounts.
    - Net Revenue: Realized revenue after applying line-item discounts.
    - Order Volume & AOV: Distinct order counts and average order value by city/month.
===============================================================================
*/
CREATE OR REPLACE VIEW gold.vw_sales_performance AS
SELECT
    fs.order_item_id,
    fs.order_id,
    fs.customer_id,
    fs.product_id,
    fs.store_id,
    fs.promotion_id,
    fs.order_date,
    dp.category_id,
    dp.supplier_id,
    dp.price          AS catalog_price,
    ds.city           AS store_city,
    dc.city           AS customer_city,
    dc.signup_date    AS customer_signup_date,

    -- Line-Item Measures & KPIs
    fs.quantity,
    fs.unit_price,
    (fs.quantity * fs.unit_price) AS gross_revenue,
    COALESCE(fr.refund, 0) AS refund_amount,
    (fs.quantity * fs.unit_price) - COALESCE(fr.refund, 0) AS net_revenue,
    CASE
        WHEN fr.return_id IS NOT NULL THEN 1
        ELSE 0
    END AS is_returned

FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
    ON fs.product_id = dp.product_id
LEFT JOIN gold.dim_stores ds
    ON fs.store_id = ds.store_id
LEFT JOIN gold.dim_customers dc
    ON fs.customer_id = dc.customer_id
LEFT JOIN gold.fact_returns fr
    ON fs.order_item_id = fr.order_item_id;
