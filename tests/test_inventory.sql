-- =====================================================================
-- tests/test_inventory.sql                  OWNER: Ayesha Tahir
-- Tests PKG_INVENTORY, triggers, audit logging, and Tahir's reports
-- Run as WMS:   @tests/test_inventory.sql
-- =====================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100
SPOOL logs/test_inventory.log

PROMPT ===== 1. Initial Low-Stock Check (PKG_INVENTORY.check_low_stock) =====
EXEC pkg_inventory.check_low_stock;

PROMPT ===== 2. Failing Cases (Expected Custom Errors -20101 to -20104) =====
PROMPT -- Test A: Over-dispatch (Product 101 in Warehouse 1 has 25; requesting 500 -> expect -20101)
BEGIN
  pkg_inventory.dispatch_stock(
    p_product_id    => 101,
    p_warehouse_id  => 1,
    p_quantity      => 500,
    p_dispatched_by => 1002,
    p_destination   => 'Karachi Retail Store'
  );
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Caught expected error: ' || SQLERRM);
END;
/

PROMPT -- Test B: Transfer to the same warehouse (Warehouse 1 -> Warehouse 1 -> expect -20102)
BEGIN
  pkg_inventory.transfer_stock(
    p_product_id        => 101,
    p_from_warehouse_id => 1,
    p_to_warehouse_id   => 1,
    p_quantity          => 5,
    p_transferred_by    => 1002
  );
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Caught expected error: ' || SQLERRM);
END;
/

PROMPT -- Test C: Direct negative stock update (expect trigger error -20104)
BEGIN
  UPDATE inventory SET quantity = -5 WHERE product_id = 101 AND warehouse_id = 1;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Caught expected error: ' || SQLERRM);
END;
/

PROMPT ===== 3. Successful Dispatch (Triggers Low-Stock Warning on Product 101) =====
-- Product 101 in Warehouse 1 has 25 units (min_stock_level = 10). Dispatching 18 leaves 7 -> warning fires!
EXEC pkg_inventory.dispatch_stock(101, 1, 18, 1002, 'Clifton Branch Karachi');

PROMPT ===== 4. Successful Inter-Warehouse Transfer (Warehouse 2 -> Warehouse 1) =====
-- Product 105 in Warehouse 2 has 140 units; transferring 20 units to Warehouse 1
EXEC pkg_inventory.transfer_stock(105, 2, 1, 20, 1005);

PROMPT ===== 5. Verify STOCK_TRANSACTION & AUDIT_LOG =====
SELECT txn_id, product_id, warehouse_id, txn_type, quantity, reference_id
FROM   stock_transaction
ORDER  BY txn_id;

SELECT audit_id, table_name, operation, record_id, old_value, new_value, changed_by
FROM   audit_log
WHERE  audit_id > (SELECT NVL(MAX(audit_id), 0) - 10 FROM audit_log)
ORDER  BY audit_id;

PROMPT ===== 6. Tahir Report 1: Low-Stock Report Query =====
SELECT w.warehouse_name,
       p.product_id,
       p.product_name,
       i.quantity        AS current_stock,
       i.min_stock_level AS min_required,
       (i.min_stock_level - i.quantity) AS shortage
FROM   inventory i
JOIN   product   p ON p.product_id   = i.product_id
JOIN   warehouse w ON w.warehouse_id = i.warehouse_id
WHERE  i.quantity < i.min_stock_level
ORDER  BY shortage DESC;

PROMPT ===== 7. Tahir Report 2: Stock Transfer History Report Query =====
SELECT st.transfer_id,
       st.transfer_date,
       p.product_name,
       wf.warehouse_name AS from_warehouse,
       wt.warehouse_name AS to_warehouse,
       st.quantity,
       e.emp_name        AS transferred_by
FROM   stock_transfer st
JOIN   product   p  ON p.product_id    = st.product_id
JOIN   warehouse wf ON wf.warehouse_id = st.from_warehouse_id
JOIN   warehouse wt ON wt.warehouse_id = st.to_warehouse_id
JOIN   employee  e  ON e.employee_id   = st.transferred_by
ORDER  BY st.transfer_id;

SPOOL OFF
PROMPT Tahir test suite finished. Check logs/test_inventory.log for saved output.