-- =====================================================================
-- tests/test_master_data.sql              OWNER: Ayesha Ismail
-- Checks that master data loaded correctly and constraints work.
-- Run as WMS:  @tests/test_master_data.sql
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
SPOOL logs/test_master_data.log

PROMPT === 1. Row counts (expected: 8, 30, 6, 3, 10, 5, 16) ===
SELECT 'CATEGORY'         AS tbl, COUNT(*) AS rows_found FROM category         UNION ALL
SELECT 'PRODUCT',                 COUNT(*) FROM product                       UNION ALL
SELECT 'SUPPLIER',                COUNT(*) FROM supplier                      UNION ALL
SELECT 'WAREHOUSE',               COUNT(*) FROM warehouse                     UNION ALL
SELECT 'EMPLOYEE',                COUNT(*) FROM employee                      UNION ALL
SELECT 'PURCHASE_ORDER',          COUNT(*) FROM purchase_order                UNION ALL
SELECT 'PURCHASE_DETAILS',        COUNT(*) FROM purchase_details;

PROMPT === 2. Purchase orders with supplier, warehouse and total value ===
COLUMN supplier_name FORMAT A32
COLUMN warehouse_name FORMAT A28
SELECT po.po_id, s.supplier_name, w.warehouse_name, po.status,
       SUM(pd.quantity * pd.unit_cost) AS po_total
FROM   purchase_order po
JOIN   supplier s         ON s.supplier_id  = po.supplier_id
JOIN   warehouse w        ON w.warehouse_id = po.warehouse_id
JOIN   purchase_details pd ON pd.po_id      = po.po_id
GROUP  BY po.po_id, s.supplier_name, w.warehouse_name, po.status
ORDER  BY po.po_id;

PROMPT === 3. Constraint checks (each of these SHOULD fail with an ORA- error) ===
PROMPT -- negative price (expect ORA-02290 ck_product_price)
INSERT INTO product VALUES (999, 'Bad Product', 1, -5, 'x', 10);
PROMPT -- unknown category (expect ORA-02291 fk_product_category)
INSERT INTO product VALUES (998, 'Bad Product 2', 99, 100, 'x', 10);
PROMPT -- invalid PO status (expect ORA-02290 ck_po_status)
UPDATE purchase_order SET status = 'WRONG' WHERE po_id = 5001;
PROMPT -- received more than ordered (expect ORA-02290 ck_pd_received)
UPDATE purchase_details SET received_qty = 9999 WHERE po_id = 5001 AND product_id = 101;
PROMPT -- invalid employee role (expect ORA-02290 ck_emp_role)
UPDATE employee SET role = 'BOSS' WHERE employee_id = 1001;

ROLLBACK;
PROMPT === Tests finished (changes rolled back) ===
SPOOL OFF
