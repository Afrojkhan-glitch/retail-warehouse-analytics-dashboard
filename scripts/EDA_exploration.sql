/*
===============================================================================
Gold Layer Analytics & EDA: Retail Warehouse Business Questions (Q1–Q15)
===============================================================================
Script Purpose:
    This script executes 15 structured exploratory and business analysis queries 
    against the 'gold' semantic views to uncover revenue drivers, return leakage, 
    customer concentration, cash reconciliation gaps, and fulfillment bottlenecks.

Analytical Domains Covered:
    - Sales & Promotions (Q1–Q3): Store/city ranking, monthly seasonality, and 
      promotion discount vs. net revenue impact.
    - Product & Store Returns (Q4–Q6): Top refund-bleeding SKUs, category return 
      rates, and store-level return exposure.
    - Customer Behavior & Cohorts (Q7–Q9, Q13): Pareto revenue concentration, 
      one-time vs. repeat economics, high-value refund risk, and monthly cohorts.
    - Cash Reconciliation & Operations (Q10–Q12, Q14–Q15): Unpaid/underpaid cash 
      leakage, fulfillment pipeline bottlenecks, cross-view reconciliation audits, 
      and shipped-but-unpaid order risk.

Source Layer:
    - gold.vw_sales_performance
    - gold.vw_product_returns_analysis
    - gold.vw_customer_360
    - gold.vw_payments_reconciliation
    - gold.vw_fulfillment_operations
    - gold.dim_stores & gold.fact_sales

Note:
    Read-only analytical script; does not modify warehouse tables or views.
===============================================================================
*/


--Q1. Store & City Revenue Ranking (Top & Bottom Performers)

-- Top 3 stores by net revenue
SELECT
    store_id,
    store_city,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_revenue), 2) AS gross_revenue,
    ROUND(SUM(net_revenue), 2) AS net_revenue
FROM gold.vw_sales_performance
GROUP BY
    store_id,
    store_city
ORDER BY
    net_revenue DESC
LIMIT 3;

-- Bottom 3 stores by net revenue
SELECT
    store_id,
    store_city,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_revenue), 2) AS gross_revenue,
    ROUND(SUM(net_revenue), 2) AS net_revenue
FROM gold.vw_sales_performance
GROUP BY
    store_id,
    store_city
ORDER BY
    net_revenue ASC
LIMIT 3;

--Q2. Monthly Seasonality & Revenue Trend
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_revenue), 2) AS total_gross_revenue,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(gross_revenue) - SUM(net_revenue), 2) AS revenue_deductions
FROM gold.vw_sales_performance
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    order_year ASC,
    order_month ASC;

--Q3. Promotion Effectiveness vs. Margin Erosion
SELECT
    s.promotion_id,
    p.discount,
    COUNT(DISTINCT s.order_id) AS total_orders,
    SUM(s.quantity) AS total_units_sold,
    ROUND(SUM(s.gross_revenue), 2) AS total_gross_revenue,
    ROUND(SUM(s.net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(s.gross_revenue) - SUM(s.net_revenue), 2) AS gross_to_net_gap,
    ROUND(SUM(s.net_revenue) / NULLIF(COUNT(DISTINCT s.order_id), 0), 2) AS avg_order_value
FROM gold.vw_sales_performance AS s
LEFT JOIN bronze.promotions AS p
    ON s.promotion_id = p.promotion_id
GROUP BY
    s.promotion_id,
    p.discount
ORDER BY
    total_net_revenue DESC;

--Q4. Top 10 Products by Refund Loss & Return Rate
SELECT
    product_id,
    SUM(units_sold) AS total_sold_units,
    SUM(returned_items) AS total_refunded_units,
    ROUND(SUM(returned_items) / NULLIF(SUM(units_sold), 0), 4) AS return_rate,
    ROUND(SUM(total_refunds), 2) AS total_refunds
FROM gold.vw_product_returns_analysis
GROUP BY
    product_id
ORDER BY
    total_refunds DESC
LIMIT 10;

--Q5. Category Revenue vs. Return Rate
WITH category_returns AS (
    SELECT
        category_id,
        SUM(total_orders) AS total_orders,
        SUM(units_sold) AS total_sold_units,
        SUM(returned_items) AS total_refunded_units,
        SUM(total_refunds) AS total_refunds,
        SUM(returned_items) / NULLIF(SUM(units_sold), 0) AS return_rate
    FROM gold.vw_product_returns_analysis
    GROUP BY
        category_id
),
category_sales AS (
    SELECT
        category_id,
        SUM(gross_revenue) AS total_gross_revenue,
        SUM(net_revenue) AS total_net_revenue
    FROM gold.vw_sales_performance
    GROUP BY
        category_id
)
SELECT
    r.category_id,
    ROUND(s.total_gross_revenue, 2) AS total_gross_revenue,
    ROUND(s.total_net_revenue, 2) AS total_net_revenue,
    r.total_orders,
    r.total_sold_units,
    r.total_refunded_units,
    ROUND(r.total_refunds, 2) AS total_refunds,
    ROUND(r.return_rate, 4) AS return_rate
FROM category_returns AS r
LEFT JOIN category_sales AS s
    ON r.category_id = s.category_id
ORDER BY
    r.return_rate DESC;

--Q6. Store & Category Return Exposure
WITH category_returns AS (
    SELECT
        category_id,
        SUM(units_sold) AS total_sold_units,
        SUM(returned_items) AS total_refunded_units,
        SUM(total_refunds) AS total_refunds,
        SUM(returned_items) / NULLIF(SUM(units_sold), 0) AS category_return_rate
    FROM gold.vw_product_returns_analysis
    GROUP BY
        category_id
),
store_category_sales AS (
    SELECT
        store_id,
        category_id,
        SUM(gross_revenue) AS total_gross_revenue,
        SUM(net_revenue) AS total_net_revenue
    FROM gold.vw_sales_performance
    GROUP BY
        store_id,
        category_id
)
SELECT
    s.store_id,
    ds.city,
    s.category_id,
    ROUND(s.total_gross_revenue, 2) AS total_gross_revenue,
    ROUND(s.total_net_revenue, 2) AS total_net_revenue,
    ROUND(r.category_return_rate, 4) AS category_return_rate,
    ROUND(s.total_net_revenue * COALESCE(r.category_return_rate, 0), 2) AS estimated_return_exposure
FROM store_category_sales AS s
LEFT JOIN gold.dim_stores AS ds
    ON s.store_id = ds.store_id
LEFT JOIN category_returns AS r
    ON s.category_id = r.category_id
ORDER BY
    estimated_return_exposure DESC;

--Q7. Customer Revenue Concentration (Pareto Check)
WITH customer_spend AS (
    SELECT
        customer_id,
        SUM(net_spend) AS net_spend,
        NTILE(10) OVER (ORDER BY SUM(net_spend) DESC) AS decile
    FROM gold.vw_customer_360
    GROUP BY
        customer_id
)
SELECT
    ROUND(100.0 * SUM(CASE WHEN decile = 1 THEN net_spend ELSE 0 END) / NULLIF(SUM(net_spend), 0), 2) AS top_10_pct_revenue_share,
    ROUND(100.0 * SUM(CASE WHEN decile IN (1, 2) THEN net_spend ELSE 0 END) / NULLIF(SUM(net_spend), 0), 2) AS top_20_pct_revenue_share
FROM customer_spend;

--Q8. One-Time vs. Repeat Buyer Economics
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time'
        WHEN total_orders > 1 THEN 'Repeat'
        ELSE 'Zero Orders'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_of_customers,
    ROUND(SUM(net_spend), 2) AS total_net_spend,
    ROUND(100.0 * SUM(net_spend) / NULLIF(SUM(SUM(net_spend)) OVER (), 0), 2) AS pct_of_revenue,
    ROUND(AVG(net_spend), 2) AS avg_net_spend_per_customer
FROM gold.vw_customer_360
GROUP BY
    CASE
        WHEN total_orders = 1 THEN 'One-Time'
        WHEN total_orders > 1 THEN 'Repeat'
        ELSE 'Zero Orders'
    END
ORDER BY
    total_net_spend DESC;

--Q9. High-Value Customer Return & Refund Risk
WITH customer_spend_and_returns AS (
    SELECT
        customer_id,
        SUM(gross_revenue) AS total_gross_revenue,
        SUM(net_revenue) AS total_net_revenue,
        SUM(COALESCE(refund_amount, 0)) AS total_refund_amount,
        SUM(COALESCE(returned_quantity, 0)) AS total_returned_units,
        SUM(COALESCE(quantity, 0)) AS total_sold_units,
        NTILE(4) OVER (ORDER BY SUM(net_revenue) DESC) AS spend_quartile
    FROM gold.vw_sales_performance
    GROUP BY
        customer_id
)
SELECT
    customer_id,
    spend_quartile,
    ROUND(total_gross_revenue, 2) AS total_gross_revenue,
    ROUND(total_net_revenue, 2) AS total_net_revenue,
    ROUND(total_refund_amount, 2) AS total_refund_amount,
    ROUND(total_refund_amount / NULLIF(total_gross_revenue, 0), 4) AS refund_to_gross_ratio,
    ROUND(total_returned_units / NULLIF(total_sold_units, 0), 4) AS unit_return_rate
FROM customer_spend_and_returns
WHERE spend_quartile = 1
  AND total_refund_amount > 0
ORDER BY
    total_refund_amount DESC;

--Q10. Unpaid & Underpaid Cash Leakage by Store
SELECT
    store_id,
    COUNT(DISTINCT order_id) AS affected_orders,
    SUM(CASE WHEN reconciliation_status = 'Unpaid' THEN 1 ELSE 0 END) AS unpaid_orders,
    SUM(CASE WHEN reconciliation_status = 'Underpaid' THEN 1 ELSE 0 END) AS underpaid_orders,
    ROUND(SUM(balance_due), 2) AS total_uncollected_balance,
    ROUND(100.0 * SUM(balance_due) / NULLIF(SUM(SUM(balance_due)) OVER (), 0), 2) AS pct_of_total_leakage
FROM gold.vw_payments_reconciliation
WHERE reconciliation_status IN ('Unpaid', 'Underpaid')
  AND COALESCE(balance_due, 0) > 0
GROUP BY
    store_id
ORDER BY
    total_uncollected_balance DESC;

--Q11. Fulfillment Pipeline Bottlenecks & Stuck Revenue
SELECT
    fulfillment_stage,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(100.0 * COUNT(DISTINCT order_id) / NULLIF(SUM(COUNT(DISTINCT order_id)) OVER (), 0), 2) AS pct_of_orders,
    ROUND(SUM(order_gross_amount), 2) AS gross_revenue_in_stage,
    ROUND(100.0 * SUM(order_gross_amount) / NULLIF(SUM(SUM(order_gross_amount)) OVER (), 0), 2) AS pct_of_gross_revenue
FROM gold.vw_fulfillment_operations
GROUP BY
    fulfillment_stage
ORDER BY
    gross_revenue_in_stage DESC;

--Q12. Store-Level Return & Unpaid Order Rate Check
SELECT
    store_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN COALESCE(is_returned, 0) = 1 OR COALESCE(refund_amount, 0) > 0 THEN order_id END)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS returned_order_rate_pct
FROM gold.vw_sales_performance
GROUP BY
    store_id
ORDER BY
    total_net_revenue DESC;

--Q13. Acquisition Cohort Retention & Lifetime Net Revenue
WITH customer_cohorts AS (
    SELECT
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month
    FROM gold.fact_sales
    GROUP BY
        customer_id
),
customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS orders_placed,
        SUM(net_revenue) AS lifetime_net_revenue
    FROM gold.vw_sales_performance
    GROUP BY
        customer_id
)
SELECT
    c.cohort_month,
    COUNT(*) AS cohort_customers,
    ROUND(100.0 * SUM(CASE WHEN o.orders_placed > 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2) AS repeat_customer_rate_pct,
    ROUND(AVG(o.lifetime_net_revenue), 2) AS avg_ltv_net_revenue,
    ROUND(SUM(o.lifetime_net_revenue), 2) AS total_cohort_revenue
FROM customer_cohorts AS c
JOIN customer_orders AS o
    ON c.customer_id = o.customer_id
GROUP BY
    c.cohort_month
ORDER BY
    c.cohort_month ASC;

--Q14. Cross-View Revenue & Payment Reconciliation Audit
SELECT
    'vw_sales_performance' AS source_name,
    COUNT(DISTINCT order_id) AS distinct_orders,
    ROUND(SUM(gross_revenue), 2) AS total_gross,
    ROUND(SUM(net_revenue), 2) AS total_net_or_reconstructed
FROM gold.vw_sales_performance

UNION ALL

SELECT
    'vw_payments_reconciliation' AS source_name,
    COUNT(DISTINCT order_id) AS distinct_orders,
    ROUND(SUM(order_gross_amount), 2) AS total_gross,
    ROUND(SUM(paid_amount + COALESCE(balance_due, 0)), 2) AS total_net_or_reconstructed
FROM gold.vw_payments_reconciliation;

--Q15. Fulfilled or In-Progress Orders with Unpaid/Underpaid Balances
SELECT
    f.order_id,
    f.fulfillment_stage,
    p.reconciliation_status,
    ROUND(p.paid_amount, 2) AS paid_amount,
    ROUND(p.balance_due, 2) AS balance_due
FROM gold.vw_fulfillment_operations AS f
JOIN gold.vw_payments_reconciliation AS p
    ON f.order_id = p.order_id
WHERE f.fulfillment_stage IN ('Fulfilled', 'In Progress')
  AND p.reconciliation_status IN ('Unpaid', 'Underpaid')
ORDER BY
    p.balance_due DESC;
