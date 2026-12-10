/*
===============================================================================
Gold Report: Customer 360 & Spend Segmentation (vw_customer_360)
===============================================================================
Script Purpose:
    This view builds a unified customer-level profile tracking lifetime order 
    frequency, cumulative net spend, recency, and geographic distribution.

Grain:
    One row per unique customer (customer_id).

Source Layer:
    - gold.dim_customers
    - gold.fact_orders
    - gold.fact_payments

Key Metrics & Logic:
    - Lifetime Net Spend: Total realized spend across all completed orders.
    - Order Frequency & Recency: Total distinct orders and days since last purchase.
    - Customer Tiering: Segments customers by spend contribution and geography.
===============================================================================
*/

CREATE OR REPLACE VIEW gold.vw_customer_360 AS
 select 
 dc.customer_id,
 dc.city,
 dc.signup_date,
 count(distinct fs.order_id) as total_orders,
COALESCE(SUM(fs.quantity), 0) as total_units,
 COALESCE(sum(fs.quantity * fs.unit_price),0) as lifetime_spend,
 COALESCE(sum(fr.refund), 0) as total_refunds,
COALESCE(SUM(fs.quantity * fs.unit_price), 0) - COALESCE(SUM(fr.refund), 0) AS net_spend,
 MIN(fs.order_date) as first_order_date,
 MAX(fs.order_date) as last_order_date
 FROM gold.dim_customers dc left join gold.fact_sales fs on
 dc.customer_id = fs.customer_id left join gold.fact_returns fr on
 fs.order_item_id = fr.order_item_id
 group by dc.customer_id, dc.city, dc.signup_date;
