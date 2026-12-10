--=======================================================================================================
 -- DATA ANALYSIS ANSWER QUESTIONS
 --=======================================================================================================


 -- Q1. Store & Regional Ranking: Which stores and cities generate the highest gross revenue, net revenue, 
 --and total order volume—and which stores underperform?

 select 
 store_id, store_city,
 sum(net_revenue) as net_revenue,
 sum(gross_revenue) as gross_revenue,
 count(order_id) as total_orders
 from gold.vw_sales_performance
 group by store_id,store_city 
 ORDER BY net_revenue desc
 limit 3;
 select 
 store_id, store_city,
 sum(net_revenue) as net_revenue,
 sum(gross_revenue) as gross_revenue,
 count(order_id) as total_orders
 from gold.vw_sales_performance
 group by store_id,store_city 
 ORDER BY net_revenue asc
 limit 3;

 -- Q2. Seasonality & Growth Trend: How do monthly revenue and order counts trend over time (peak months, slow periods, or sudden drops)?
 select 
 year(order_date) as year,
 month(order_date) as month,
 count(distinct order_id) as total_orders,
 sum(gross_revenue) as total_gross,
 sum(net_revenue) as total_revenue,
 sum(gross_revenue) - sum(net_revenue) as revenue_deductions
 from gold.vw_sales_performance
 group by month(order_date),year(order_date)
 order by year(order_date) asc,month(order_date) asc;

-- Q3. Promotion Impact: Do promoted orders drive higher average order value (AOV) and unit volume compared to non-promoted orders, 
-- or do they erode net margin?

SELECT
    s.promotion_id,
    p.discount,
    COUNT(DISTINCT s.order_id) AS total_orders,
    SUM(s.quantity) AS total_units_sold,
    SUM(s.gross_revenue) AS total_gross_revenue,
    SUM(s.net_revenue) AS total_net_revenue,
    SUM(s.gross_revenue) - SUM(s.net_revenue) AS gross_to_net_gap,
    SUM(s.net_revenue) / NULLIF(COUNT(DISTINCT s.order_id), 0) AS avg_order_value
FROM gold.vw_sales_performance AS s
LEFT JOIN bronze.promotions AS p
    ON s.promotion_id = p.promotion_id
GROUP BY
    s.promotion_id,
    p.discount
ORDER BY
    total_net_revenue DESC;

 -- Q4. Top Return Bleeders: Which top 10 products have the highest refund dollar loss and return rate (refunded_units / sold_units)?

 select 
 product_id,
 sum(total_refunds) total_refunds,
 sum(units_sold) as total_sold_units,
 sum(returned_items) as total_refunded_units,
 returned_items / units_sold as total_return
 from gold.vw_product_returns_analysis
 group by product_id
 order by total_refunds desc
 limit 10;

-- Q5. Category Quality vs. Volume: Which product categories generate strong net sales versus categories with chronically high return rates?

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
        SUM(net_revenue) AS total_net_revenue,
        SUM(gross_revenue) AS total_gross_revenue
    FROM gold.vw_sales_performance
    GROUP BY
        category_id
)
SELECT
    r.category_id,
    s.total_net_revenue,
    s.total_gross_revenue,
    r.total_orders,
    r.total_sold_units,
    r.total_refunded_units,
    r.total_refunds,
    r.return_rate
FROM category_returns AS r
LEFT JOIN category_sales AS s
    ON r.category_id = s.category_id
ORDER BY
    r.return_rate DESC;

 -- Q6. Store-Level Return Spikes: Are high return rates concentrated in specific stores (pointing to local handling/fulfillment issues) 
 --or spread evenly across all locations?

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
    s.total_gross_revenue,
    s.total_net_revenue,
    r.category_return_rate,
    s.total_net_revenue * COALESCE(r.category_return_rate, 0) AS estimated_return_exposure
FROM store_category_sales AS s
LEFT JOIN gold.dim_stores AS ds
    ON s.store_id = ds.store_id
LEFT JOIN category_returns AS r
    ON s.category_id = r.category_id
ORDER BY
    estimated_return_exposure DESC;

 -- Q7. Revenue Concentration (Pareto Check): What percentage of total net revenue comes from the top 10%–20% of customers?

 WITH customer_spend AS (
    SELECT 
        customer_id,
        SUM(net_spend) AS net_spend,
        NTILE(10) OVER (ORDER BY SUM(net_spend) DESC) AS decile
    FROM gold.vw_customer_360
    GROUP BY customer_id
)
SELECT 
    ROUND(100.0 * SUM(CASE WHEN decile = 1 THEN net_spend ELSE 0 END) / SUM(net_spend), 2) AS top_10_pct_revenue_share,
    ROUND(100.0 * SUM(CASE WHEN decile IN (1, 2) THEN net_spend ELSE 0 END) / SUM(net_spend), 2) AS top_20_pct_revenue_share
FROM customer_spend;

--Q8.Repeat vs. One-Time Buyers: What is the split between one-time buyers and repeat customers, and how does lifetime net spend differ between segments?

SELECT 
    CASE 
        WHEN total_orders = 1 THEN 'One-Time'
        WHEN total_orders > 1 THEN 'Repeat'
        ELSE 'Zero Orders'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(SUM(net_spend), 2) AS total_net_spend,
    ROUND(100.0 * SUM(net_spend) / SUM(SUM(net_spend)) OVER (), 2) AS pct_of_revenue,
    ROUND(AVG(net_spend), 2) AS avg_net_spend_per_customer
FROM gold.vw_customer_360
GROUP BY customer_type
ORDER BY total_net_spend DESC;


--Q9 High-Value Return Risk: Which high-spending customers also have unusually high refund totals or return ratios?

WITH customer_metrics AS (
    SELECT
        customer_id,
        MAX(total_orders) AS order_count,
        SUM(net_spend) AS total_net_spend,
        NTILE(4) OVER (ORDER BY SUM(net_spend) DESC) AS spend_quartile
    FROM gold.vw_customer_360
    GROUP BY customer_id
),
tiered_customers AS (
    SELECT
        customer_id,
        order_count,
        total_net_spend,
        CASE
            WHEN spend_quartile = 1 AND order_count > 1 THEN 'VIP / High-Value Repeat'
            WHEN spend_quartile = 1 THEN 'High-Value One-Time'
            WHEN spend_quartile IN (2, 3) THEN 'Mid-Value'
            ELSE 'Low-Value'
        END AS value_tier
    FROM customer_metrics
)
SELECT
    value_tier,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    SUM(order_count) AS total_orders,
    ROUND(SUM(total_net_spend), 2) AS total_net_spend,
    ROUND(100.0 * SUM(total_net_spend) / NULLIF(SUM(SUM(total_net_spend)) OVER (), 0), 2) AS pct_of_revenue,
    ROUND(SUM(total_net_spend) / NULLIF(SUM(order_count), 0), 2) AS net_spend_per_order
FROM tiered_customers
GROUP BY value_tier
ORDER BY total_net_spend DESC;
-- Q10 Cash Leakage & Uncollected Revenue: How much total revenue is tied up in Unpaid and Underpaid orders (SUM(balance_due)), 
--and which stores carry the largest unpaid balances?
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
GROUP BY store_id
ORDER BY total_uncollected_balance DESC;

-- Q11. Fulfillment Pipeline Bottlenecks: What percentage of orders sit in Pending Shipment, In Progress, and Fulfilled—and 
--how much gross revenue is stuck in unshipped orders?
SELECT
    fulfillment_stage,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(100.0 * COUNT(DISTINCT order_id) / NULLIF(SUM(COUNT(DISTINCT order_id)) OVER (), 0), 2) AS pct_of_orders,
    ROUND(SUM(order_gross_amount), 2) AS gross_revenue_in_stage,
    ROUND(100.0 * SUM(order_gross_amount) / NULLIF(SUM(SUM(order_gross_amount)) OVER (), 0), 2) AS pct_of_gross_revenue
FROM gold.vw_fulfillment_operations
GROUP BY fulfillment_stage
ORDER BY gross_revenue_in_stage DESC;

-- Q12.Employee Sales & Return Performance (gold.dim_employees + gold.fact_sales): Which sales employees generate 
--the highest net revenue and order volume, and do any employees have unusually high return or unpaid-order rates?
SELECT
    e.employee_id,
    COUNT(DISTINCT s.order_id) AS total_orders,
    ROUND(SUM(s.net_revenue), 2) AS total_net_revenue,
    ROUND(100.0 * SUM(CASE WHEN COALESCE(s.is_returned, 0) = 1 OR s.refund_amount > 0 THEN 1 ELSE 0 END)
          / NULLIF(COUNT(DISTINCT s.order_id), 0), 2) AS return_order_rate_pct
FROM gold.vw_sales_performance s
LEFT JOIN gold.dim_employees e
    ON s.store_id = e.store_id
GROUP BY e.employee_id
ORDER BY total_net_revenue DESC;


--Q13. Customer Cohort Retention (gold.vw_customer_360 + gold.fact_sales): How does repeat order rate and lifetime value vary by customer acquisition month/quarter?
WITH customer_cohorts AS (
    SELECT
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month
    FROM gold.fact_sales
    GROUP BY customer_id
),
customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS orders_placed,
        SUM(net_revenue) AS lifetime_net_revenue
    FROM gold.vw_sales_performance
    GROUP BY customer_id,order_id
)
SELECT
    c.cohort_month,
    COUNT(*) AS cohort_customers,
    ROUND(100.0 * SUM(CASE WHEN o.orders_placed > 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2) AS repeat_customer_rate_pct,
    ROUND(AVG(o.lifetime_net_revenue), 2) AS avg_ltv_net_revenue,
    ROUND(SUM(o.lifetime_net_revenue), 2) AS total_cohort_revenue
FROM customer_cohorts c
JOIN customer_orders o
    ON c.customer_id = o.customer_id
GROUP BY c.cohort_month
ORDER BY c.cohort_month;

--Q14. Warehouse Data Quality & Reconciliation Audit: Do total gross sales, refunds, and payments across 
SELECT
    'fact_sales' AS source_name,
    COUNT(DISTINCT order_id) AS distinct_orders,
    ROUND(SUM(gross_revenue), 2) AS total_gross,
    ROUND(SUM(net_revenue), 2) AS total_net
FROM gold.vw_sales_performance
UNION ALL
SELECT
    'vw_payments_reconciliation' AS source_name,
    COUNT(DISTINCT order_id) AS distinct_orders,
    ROUND(SUM(order_gross_amount), 2) AS total_gross,
    ROUND(SUM(paid_amount + COALESCE(balance_due, 0)), 2) AS total_reconstructed_gross
FROM gold.vw_payments_reconciliation;

--Q15. Unpaid vs. Shipped Risk: Are there orders marked as Fulfilled or In Progress in vw_fulfillment_operations 
--that are still Unpaid or Underpaid in vw_payments_reconciliation (revenue leakage risk)?
SELECT
    f.order_id,
    f.fulfillment_stage,
    p.reconciliation_status,
    ROUND(p.paid_amount, 2) AS paid_amount,
    ROUND(p.balance_due, 2) AS balance_due
FROM gold.vw_fulfillment_operations f
JOIN gold.vw_payments_reconciliation p
    ON f.order_id = p.order_id
WHERE f.fulfillment_stage IN ('Fulfilled', 'In Progress')
  AND p.reconciliation_status IN ('Unpaid', 'Underpaid')
ORDER BY p.balance_due DESC;
