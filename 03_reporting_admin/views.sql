-- =====================================================================
-- 03_reporting_admin/views.sql                      OWNER: Tooba
-- Reporting views and materialized views (no overlap with Parts 1 & 2)
-- Uses: SUM, COUNT, AVG, MIN, MAX, GROUP BY, HAVING
-- =====================================================================

-- 1. Total distinct products and units per warehouse
CREATE OR REPLACE VIEW v_products_per_warehouse AS
SELECT w.warehouse_id,
       w.warehouse_name,
       COUNT(DISTINCT i.product_id) AS total_products,
       NVL(SUM(i.quantity), 0)      AS total_units
FROM   warehouse w
LEFT JOIN inventory i ON i.warehouse_id = w.warehouse_id
GROUP  BY w.warehouse_id, w.warehouse_name;

-- 2. Warehouse-wise inventory summary (SUM, COUNT, AVG, MIN, MAX)
CREATE OR REPLACE VIEW v_warehouse_inventory_summary AS
SELECT w.warehouse_id,
       w.warehouse_name,
       COUNT(i.product_id)                    AS sku_count,
       NVL(SUM(i.quantity), 0)                AS total_quantity,
       ROUND(NVL(AVG(i.quantity), 0), 2)      AS avg_stock_qty,
       NVL(MIN(i.quantity), 0)                AS min_stock_qty,
       NVL(MAX(i.quantity), 0)                AS max_stock_qty,
       NVL(SUM(i.quantity * p.unit_price), 0) AS total_stock_value
FROM   warehouse w
LEFT JOIN inventory i ON i.warehouse_id = w.warehouse_id
LEFT JOIN product   p ON p.product_id   = i.product_id
GROUP  BY w.warehouse_id, w.warehouse_name;

-- 3. Incoming vs outgoing stock movement per warehouse
CREATE OR REPLACE VIEW v_incoming_vs_outgoing AS
SELECT w.warehouse_id,
       w.warehouse_name,
       NVL(SUM(CASE WHEN st.txn_type IN ('RECEIPT', 'TRANSFER_IN')  THEN st.quantity ELSE 0 END), 0) AS total_incoming,
       NVL(SUM(CASE WHEN st.txn_type IN ('DISPATCH', 'TRANSFER_OUT') THEN st.quantity ELSE 0 END), 0) AS total_outgoing,
       NVL(SUM(CASE WHEN st.txn_type IN ('RECEIPT', 'TRANSFER_IN')  THEN st.quantity ELSE -st.quantity END), 0) AS net_movement
FROM   warehouse w
LEFT JOIN stock_transaction st ON st.warehouse_id = w.warehouse_id
GROUP  BY w.warehouse_id, w.warehouse_name;

-- 4. Most frequently dispatched products (uses GROUP BY + HAVING)
CREATE OR REPLACE VIEW v_most_dispatched_products AS
SELECT p.product_id,
       p.product_name,
       COUNT(sd.dispatch_id)       AS dispatch_count,
       SUM(sd.quantity)            AS total_dispatched_qty,
       ROUND(AVG(sd.quantity), 2)  AS avg_dispatch_qty
FROM   product p
JOIN   stock_dispatch sd ON sd.product_id = p.product_id
GROUP  BY p.product_id, p.product_name
HAVING COUNT(sd.dispatch_id) >= 1
ORDER  BY total_dispatched_qty DESC;

-- 5. Materialized View: Warehouse Inventory Summary
CREATE MATERIALIZED VIEW mv_inventory_summary
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT w.warehouse_id,
       w.warehouse_name,
       COUNT(i.product_id)                    AS sku_count,
       NVL(SUM(i.quantity), 0)                AS total_quantity,
       NVL(SUM(i.quantity * p.unit_price), 0) AS total_stock_value
FROM   warehouse w
LEFT JOIN inventory i ON i.warehouse_id = w.warehouse_id
LEFT JOIN product   p ON p.product_id   = i.product_id
GROUP  BY w.warehouse_id, w.warehouse_name;

-- 6. Materialized View: Most Dispatched Products (from STOCK_TRANSACTION)
CREATE MATERIALIZED VIEW mv_most_dispatched
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT p.product_id,
       p.product_name,
       COUNT(st.txn_id)  AS dispatch_events,
       SUM(st.quantity)  AS total_dispatched_qty
FROM   product p
JOIN   stock_transaction st ON st.product_id = p.product_id
WHERE  st.txn_type = 'DISPATCH'
GROUP  BY p.product_id, p.product_name
HAVING SUM(st.quantity) > 0;

PROMPT Tooba views and materialized views created.
