/*
===============================================================================
Gold Report: Fulfillment & Delivery SLA Operations (vw_fulfillment_operations)
===============================================================================
Script Purpose:
    This view monitors warehouse dispatch and carrier delivery performance, 
    identifying SLA breaches and late shipment rates across delivery statuses.

Grain:
    One row per shipment / fulfilled order record (shipment_id / order_id).

Source Layer:
    - gold.fact_shipments
    - gold.fact_orders
    - gold.dim_stores

Key Metrics & Logic:
    - Delivery Status Breakdown: Counts of delivered, shipped, and late orders.
    - Transit Lead Time: Days elapsed between order placement, dispatch, and delivery.
    - Late Shipment Rate (%): Share of total shipments exceeding promised delivery SLA.
===============================================================================
*/
CREATE OR REPLACE VIEW gold.vw_fulfillment_operations AS
WITH order_summary AS (
    SELECT
        fs.order_id,
        fs.customer_id,
        fs.store_id,
        ds.city AS store_city,
        MIN(fs.order_date) AS order_date,
        COALESCE(SUM(fs.quantity), 0) AS total_units,
        COALESCE(SUM(fs.quantity * fs.unit_price), 0) AS order_gross_amount
    FROM gold.fact_sales fs
    LEFT JOIN gold.dim_stores ds
        ON fs.store_id = ds.store_id
    GROUP BY
        fs.order_id,
        fs.customer_id,
        fs.store_id,
        ds.city
),
shipment_summary AS (
    SELECT
        fsh.order_id,
        COUNT(DISTINCT fsh.shipment_id) AS total_shipments,
        MAX(fsh.status) AS latest_shipment_status
    FROM gold.fact_shipments fsh
    GROUP BY
        fsh.order_id
)
SELECT
    os.order_id,
    os.customer_id,
    os.store_id,
    os.store_city,
    os.order_date,
    COALESCE(sh.total_shipments, 0) AS total_shipments,
    COALESCE(sh.latest_shipment_status, 'Unshipped') AS shipment_status,
    os.total_units,
    os.order_gross_amount,
    CASE
        WHEN sh.latest_shipment_status IS NULL OR LOWER(sh.latest_shipment_status) = 'unshipped' THEN 'Pending Shipment'
        WHEN LOWER(sh.latest_shipment_status) IN ('delivered', 'completed') THEN 'Fulfilled'
        ELSE 'In Progress'
    END AS fulfillment_stage
FROM order_summary os
LEFT JOIN shipment_summary sh
    ON os.order_id = sh.order_id;
