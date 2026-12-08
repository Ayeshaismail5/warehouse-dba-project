-- =====================================================================
-- tests/test_procurement.sql              OWNER: Ayesha Ismail
-- End-to-end test of PKG_PROCUREMENT and its triggers.
-- Run as WMS:  @tests/test_procurement.sql
-- This test COMMITS data. To reset: @uninstall.sql then @install.sql
-- =====================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100
COLUMN warehouse_name FORMAT A28
COLUMN product_name   FORMAT A28
SPOOL logs/test_procurement.log

VARIABLE v_po  NUMBER
VARIABLE v_po2 NUMBER

PROMPT === 1. Create a PO (supplier 201, warehouse 1, employee 1002) and add two items
EXEC pkg_procurement.create_po(201, 1, 1002, :v_po)
EXEC pkg_procurement.add_po_item(:v_po, 101, 5)
EXEC pkg_procurement.add_po_item(:v_po, 104, 50, 3000)
EXEC pkg_procurement.print_po(:v_po)

PROMPT === 2. Receive part of the order: status should become PARTIAL
EXEC pkg_procurement.receive_stock(:v_po, 101, 3)
SELECT pkg_procurement.get_po_status(:v_po) AS po_status FROM dual;
SELECT product_id, warehouse_id, quantity FROM inventory WHERE product_id = 101 AND warehouse_id = 1;

PROMPT === 3. Receive the rest: status should become RECEIVED
EXEC pkg_procurement.receive_stock(:v_po, 101, 2)
EXEC pkg_procurement.receive_stock(:v_po, 104, 50)
SELECT pkg_procurement.get_po_status(:v_po) AS po_status FROM dual;
EXEC pkg_procurement.print_po(:v_po)

PROMPT === 4. Stock movements logged for this PO
SELECT txn_id, product_id, warehouse_id, txn_type, quantity, reference_id
FROM   stock_transaction WHERE reference_id = :v_po ORDER BY txn_id;

PROMPT === 5. Error cases (every line below should say "Expected error")
BEGIN pkg_procurement.receive_stock(:v_po, 101, 1);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20004 closed PO): ' || SQLERRM); END;
/
BEGIN pkg_procurement.receive_stock(5001, 101, 999);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20006 over-receive): ' || SQLERRM); END;
/
BEGIN pkg_procurement.receive_stock(5001, 130, 1);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20003 item not on PO): ' || SQLERRM); END;
/
BEGIN pkg_procurement.receive_stock(5001, 101, 0);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20007 zero qty): ' || SQLERRM); END;
/
BEGIN pkg_procurement.add_po_item(:v_po, 102, 5);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20004 add to closed PO): ' || SQLERRM); END;
/
BEGIN pkg_procurement.add_po_item(5001, 101, 5);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20005 duplicate item): ' || SQLERRM); END;
/
BEGIN pkg_procurement.cancel_po(:v_po);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20008 cancel received PO): ' || SQLERRM); END;
/
BEGIN pkg_procurement.create_po(999, 1, 1002, :v_po2);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (-20002 unknown supplier): ' || SQLERRM); END;
/
BEGIN INSERT INTO purchase_details VALUES (:v_po, 102, 5, 100, 0);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error (trigger -20010, direct insert): ' || SQLERRM); END;
/
ROLLBACK;

PROMPT === 6. Cancel a fresh PO: status should become CANCELLED
EXEC pkg_procurement.create_po(202, 2, 1005, :v_po2)
EXEC pkg_procurement.add_po_item(:v_po2, 105, 10)
EXEC pkg_procurement.cancel_po(:v_po2)
SELECT pkg_procurement.get_po_status(:v_po2) AS po_status FROM dual;

PROMPT === 7. Receive the whole sample PO 5002 in one call
EXEC pkg_procurement.receive_full_po(5002)
EXEC pkg_procurement.print_po(5002)

PROMPT === 8. Inventory after receiving
SELECT w.warehouse_name, p.product_name, i.quantity
FROM   inventory i
JOIN   warehouse w ON w.warehouse_id = i.warehouse_id
JOIN   product p   ON p.product_id   = i.product_id
ORDER  BY w.warehouse_name, p.product_id;

PROMPT === 9. Reports
SELECT * FROM v_supplier_purchase_report ORDER BY supplier_id;
SELECT txn_id, warehouse_name, product_name, quantity, po_id FROM v_incoming_stock_report ORDER BY txn_id;

SPOOL OFF
