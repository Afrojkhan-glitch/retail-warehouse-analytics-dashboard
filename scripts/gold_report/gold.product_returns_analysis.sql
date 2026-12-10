/*
===============================================================================
Gold Report: Product Returns & Revenue Leakage Analysis (vw_product_returns_analysis)
===============================================================================
Script Purpose:
    This view tracks returned units, refund outflows, and return rates by 
    product SKU and category to pinpoint high-leakage items.

Grain:
    One row per product / return event summary (product_id).

Source Layer:
    - gold.fact_returns
    - gold.fact_orders
    - gold.dim_products

Key Metrics & Logic:
    - Total Refund Leakage: Cumulative monetary value refunded to customers.
    - Return Rate (%): Returned units divided by total units sold per product.
    - Top Return Drivers: Ranks SKUs contributing the highest refund loss.
===============================================================================
*/
 CREATE OR REPLACE VIEW gold.vw_product_returns_analysis AS
SELECT
    dp.product_id,
    dp.category_id,
    dp.supplier_id,
    dp.price AS catalog_price,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    COALESCE(SUM(fs.quantity), 0) AS units_sold,
    COUNT(fr.return_id) AS returned_items,
    CASE
        WHEN COALESCE(SUM(fs.quantity), 0) = 0 THEN 0
        ELSE COUNT(fr.return_id) / SUM(fs.quantity)
    END AS return_rate,
    COALESCE(SUM(fr.refund), 0) AS total_refunds

FROM gold.dim_products dp
LEFT JOIN gold.fact_sales fs
    ON dp.product_id = fs.product_id
LEFT JOIN gold.fact_returns fr
    ON fs.order_item_id = fr.order_item_id
GROUP BY
    dp.product_id,
    dp.category_id,
    dp.supplier_id,
    dp.price;
