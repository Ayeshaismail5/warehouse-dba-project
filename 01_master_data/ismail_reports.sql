-- =====================================================================
-- 01_master_data/ismail_reports.sql       OWNER: Ayesha Ismail
-- Supplier-wise purchase report and incoming stock report (as views).
-- Needs STOCK_TRANSACTION (Tooba) for the incoming report.
-- =====================================================================
CREATE OR REPLACE VIEW v_supplier_purchase_report AS
SELECT s.supplier_id,
       s.supplier_name,
       COUNT(DISTINCT po.po_id)                    AS total_orders,
       NVL(SUM(pd.quantity), 0)                    AS units_ordered,
       NVL(SUM(pd.received_qty), 0)                AS units_received,
       NVL(SUM(pd.quantity * pd.unit_cost), 0)     AS order_value,
       NVL(SUM(pd.received_qty * pd.unit_cost), 0) AS received_value
FROM   supplier s
LEFT JOIN purchase_order   po ON po.supplier_id = s.supplier_id AND po.status <> 'CANCELLED'
LEFT JOIN purchase_details pd ON pd.po_id = po.po_id
GROUP  BY s.supplier_id, s.supplier_name;

CREATE OR REPLACE VIEW v_incoming_stock_report AS
SELECT st.txn_id,
       st.txn_date,
       w.warehouse_name,
       p.product_name,
       st.quantity,
       st.reference_id AS po_id,
       s.supplier_name
FROM   stock_transaction st
JOIN   product  p ON p.product_id   = st.product_id
JOIN   warehouse w ON w.warehouse_id = st.warehouse_id
LEFT JOIN purchase_order po ON po.po_id = st.reference_id
LEFT JOIN supplier s        ON s.supplier_id = po.supplier_id
WHERE  st.txn_type = 'RECEIPT';

PROMPT Reports created: V_SUPPLIER_PURCHASE_REPORT, V_INCOMING_STOCK_REPORT.
