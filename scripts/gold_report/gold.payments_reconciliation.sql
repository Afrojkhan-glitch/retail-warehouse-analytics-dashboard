/*
===============================================================================
Gold Report: Order-to-Cash & Payments Reconciliation (vw_payments_reconciliation)
===============================================================================
Script Purpose:
    This view reconciles billed order totals against captured payments and 
    issued refunds to detect revenue leakage, underpayments, and overpayments.

Grain:
    One row per order reconciliation record (order_id).

Source Layer:
    - gold.fact_orders
    - gold.fact_payments
    - gold.fact_returns

Key Metrics & Logic:
    - Net Balance Due: Expected order amount minus net settled payments.
    - Payment Status Classification: Flags Matched, Underpaid, Overpaid, 
      Partially Refunded, and Fully Refunded orders.
    - Cash Variance: Isolates unpaid receivables vs. negative overpayment balances.
===============================================================================
*/
CREATE OR REPLACE VIEW gold.vw_payments_reconciliation AS
WITH order_totals AS (
    SELECT
        fs.order_id,
        fs.customer_id,
        fs.store_id,
        fs.order_date,
        COALESCE(SUM(fs.quantity * fs.unit_price), 0) AS order_gross_amount,
        COALESCE(SUM(fr.refund), 0) AS total_refunded
    FROM gold.fact_sales fs
    LEFT JOIN gold.fact_returns fr
        ON fs.order_item_id = fr.order_item_id
    GROUP BY
        fs.order_id,
        fs.customer_id,
        fs.store_id,
        fs.order_date
),
payment_totals AS (
    SELECT
        fp.order_id,
        COALESCE(SUM(fp.amount), 0) AS paid_amount
    FROM gold.fact_payments fp
    GROUP BY
        fp.order_id
)
SELECT
    ot.order_id,
    ot.customer_id,
    ot.store_id,
    ot.order_date,
    ot.order_gross_amount,
    ot.total_refunded,
    COALESCE(pt.paid_amount, 0) AS paid_amount,
    ot.order_gross_amount - COALESCE(pt.paid_amount, 0) AS balance_due,
    COALESCE(pt.paid_amount, 0) - ot.total_refunded AS net_cash_retained,
    CASE
        WHEN COALESCE(pt.paid_amount, 0) = 0 THEN 'Unpaid'
        WHEN ot.total_refunded >= COALESCE(pt.paid_amount, 0) AND ot.total_refunded > 0 THEN 'Fully Refunded'
        WHEN ot.total_refunded > 0 THEN 'Partially Refunded'
        WHEN COALESCE(pt.paid_amount, 0) < ot.order_gross_amount THEN 'Underpaid'
        WHEN COALESCE(pt.paid_amount, 0) > ot.order_gross_amount THEN 'Overpaid'
        ELSE 'Matched'
    END AS reconciliation_status
FROM order_totals ot
LEFT JOIN payment_totals pt
    ON ot.order_id = pt.order_id;
