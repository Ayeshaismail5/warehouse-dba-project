-- =====================================================================
-- 04_packages/pkg_procurement.sql         OWNER: Ayesha Ismail
-- Purchase order management and stock receiving.
-- Error codes used by this package: -20001 to -20099
--   -20001 PO not found              -20002 supplier/warehouse/employee/product not found
--   -20003 item is not on this PO    -20004 PO already RECEIVED or CANCELLED
--   -20005 item already on this PO   -20006 receiving more than ordered
--   -20007 quantity must be > 0      -20008 only PENDING orders can be cancelled
--   -20010 (trigger) item added to a closed PO
-- Commit rule: every procedure COMMITs on success and ROLLBACKs on failure.
-- =====================================================================
CREATE OR REPLACE PACKAGE pkg_procurement AS

  -- Create an empty PENDING purchase order; returns the new PO id.
  PROCEDURE create_po (
    p_supplier_id  IN  NUMBER,
    p_warehouse_id IN  NUMBER,
    p_employee_id  IN  NUMBER,
    p_po_id        OUT NUMBER
  );

  -- Add a product line to a PO. Unit cost defaults to the product's price.
  PROCEDURE add_po_item (
    p_po_id      IN NUMBER,
    p_product_id IN NUMBER,
    p_quantity   IN NUMBER,
    p_unit_cost  IN NUMBER DEFAULT NULL
  );

  FUNCTION get_po_total  (p_po_id IN NUMBER) RETURN NUMBER;
  FUNCTION get_po_status (p_po_id IN NUMBER) RETURN VARCHAR2;

  -- Record goods arriving for one PO line: updates the PO line, INVENTORY
  -- of the PO's warehouse, and logs a RECEIPT in STOCK_TRANSACTION.
  PROCEDURE receive_stock (
    p_po_id      IN NUMBER,
    p_product_id IN NUMBER,
    p_qty        IN NUMBER
  );

  -- Receive everything still outstanding on a PO.
  PROCEDURE receive_full_po (p_po_id IN NUMBER);

  -- Cancel a PO (only if nothing has been received yet).
  PROCEDURE cancel_po (p_po_id IN NUMBER);

  -- Print a PO summary using DBMS_OUTPUT (SET SERVEROUTPUT ON).
  PROCEDURE print_po (p_po_id IN NUMBER);

END pkg_procurement;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY pkg_procurement AS

  ------------------------------------------------------------------
  -- private helper: status of a PO, or error if it does not exist
  ------------------------------------------------------------------
  FUNCTION po_status (p_po_id IN NUMBER) RETURN VARCHAR2 IS
    v_status purchase_order.status%TYPE;
  BEGIN
    SELECT status INTO v_status FROM purchase_order WHERE po_id = p_po_id;
    RETURN v_status;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Purchase order ' || p_po_id || ' not found');
  END po_status;

  ------------------------------------------------------------------
  PROCEDURE create_po (
    p_supplier_id  IN  NUMBER,
    p_warehouse_id IN  NUMBER,
    p_employee_id  IN  NUMBER,
    p_po_id        OUT NUMBER
  ) IS
    v_cnt NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_cnt FROM supplier WHERE supplier_id = p_supplier_id;
    IF v_cnt = 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'Supplier ' || p_supplier_id || ' does not exist');
    END IF;

    SELECT COUNT(*) INTO v_cnt FROM warehouse WHERE warehouse_id = p_warehouse_id;
    IF v_cnt = 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'Warehouse ' || p_warehouse_id || ' does not exist');
    END IF;

    SELECT COUNT(*) INTO v_cnt FROM employee WHERE employee_id = p_employee_id;
    IF v_cnt = 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'Employee ' || p_employee_id || ' does not exist');
    END IF;

    p_po_id := seq_po.NEXTVAL;

    INSERT INTO purchase_order (po_id, supplier_id, warehouse_id, employee_id, order_date, status)
    VALUES (p_po_id, p_supplier_id, p_warehouse_id, p_employee_id, SYSDATE, 'PENDING');

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      p_po_id := NULL;
      RAISE;
  END create_po;

  ------------------------------------------------------------------
  PROCEDURE add_po_item (
    p_po_id      IN NUMBER,
    p_product_id IN NUMBER,
    p_quantity   IN NUMBER,
    p_unit_cost  IN NUMBER DEFAULT NULL
  ) IS
    v_status purchase_order.status%TYPE;
    v_price  product.unit_price%TYPE;
  BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
      RAISE_APPLICATION_ERROR(-20007, 'Quantity must be greater than zero');
    END IF;

    v_status := po_status(p_po_id);
    IF v_status IN ('RECEIVED', 'CANCELLED') THEN
      RAISE_APPLICATION_ERROR(-20004, 'PO ' || p_po_id || ' is ' || v_status || '; items cannot be added');
    END IF;

    BEGIN
      SELECT unit_price INTO v_price FROM product WHERE product_id = p_product_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Product ' || p_product_id || ' does not exist');
    END;

    INSERT INTO purchase_details (po_id, product_id, quantity, unit_cost, received_qty)
    VALUES (p_po_id, p_product_id, p_quantity, NVL(p_unit_cost, v_price), 0);

    COMMIT;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20005, 'Product ' || p_product_id || ' is already on PO ' || p_po_id);
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END add_po_item;

  ------------------------------------------------------------------
  FUNCTION get_po_total (p_po_id IN NUMBER) RETURN NUMBER IS
    v_total NUMBER;
    v_dummy VARCHAR2(20);
  BEGIN
    v_dummy := po_status(p_po_id);   -- raises -20001 if the PO does not exist
    SELECT NVL(SUM(quantity * unit_cost), 0) INTO v_total
    FROM   purchase_details
    WHERE  po_id = p_po_id;
    RETURN v_total;
  END get_po_total;

  ------------------------------------------------------------------
  FUNCTION get_po_status (p_po_id IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    RETURN po_status(p_po_id);
  END get_po_status;

  ------------------------------------------------------------------
  PROCEDURE receive_stock (
    p_po_id      IN NUMBER,
    p_product_id IN NUMBER,
    p_qty        IN NUMBER
  ) IS
    v_status    purchase_order.status%TYPE;
    v_warehouse purchase_order.warehouse_id%TYPE;
    v_ordered   purchase_details.quantity%TYPE;
    v_received  purchase_details.received_qty%TYPE;
  BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
      RAISE_APPLICATION_ERROR(-20007, 'Quantity received must be greater than zero');
    END IF;

    -- lock the PO row
    BEGIN
      SELECT status, warehouse_id INTO v_status, v_warehouse
      FROM   purchase_order
      WHERE  po_id = p_po_id
      FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Purchase order ' || p_po_id || ' not found');
    END;

    IF v_status IN ('RECEIVED', 'CANCELLED') THEN
      RAISE_APPLICATION_ERROR(-20004, 'PO ' || p_po_id || ' is ' || v_status || '; nothing more can be received');
    END IF;

    -- lock the PO line
    BEGIN
      SELECT quantity, received_qty INTO v_ordered, v_received
      FROM   purchase_details
      WHERE  po_id = p_po_id AND product_id = p_product_id
      FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Product ' || p_product_id || ' is not on PO ' || p_po_id);
    END;

    IF v_received + p_qty > v_ordered THEN
      RAISE_APPLICATION_ERROR(-20006,
        'Cannot receive ' || p_qty || ': only ' || (v_ordered - v_received) || ' still outstanding');
    END IF;

    -- 1) update the PO line (trigger TRG_PD_SYNC_PO_STATUS then updates the PO status)
    UPDATE purchase_details
    SET    received_qty = received_qty + p_qty
    WHERE  po_id = p_po_id AND product_id = p_product_id;

    -- 2) add the stock to the PO's warehouse (insert the row if it does not exist yet)
    MERGE INTO inventory i
    USING (SELECT p_product_id AS product_id, v_warehouse AS warehouse_id FROM dual) s
    ON    (i.product_id = s.product_id AND i.warehouse_id = s.warehouse_id)
    WHEN MATCHED THEN
      UPDATE SET i.quantity = i.quantity + p_qty, i.last_updated = SYSDATE
    WHEN NOT MATCHED THEN
      INSERT (product_id, warehouse_id, quantity, last_updated)
      VALUES (s.product_id, s.warehouse_id, p_qty, SYSDATE);

    -- 3) log the movement
    INSERT INTO stock_transaction
           (txn_id, product_id, warehouse_id, txn_type, quantity, txn_date, reference_id)
    VALUES (seq_stock_txn.NEXTVAL, p_product_id, v_warehouse, 'RECEIPT', p_qty, SYSDATE, p_po_id);

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END receive_stock;

  ------------------------------------------------------------------
  PROCEDURE receive_full_po (p_po_id IN NUMBER) IS
    v_status purchase_order.status%TYPE;
  BEGIN
    v_status := po_status(p_po_id);
    IF v_status IN ('RECEIVED', 'CANCELLED') THEN
      RAISE_APPLICATION_ERROR(-20004, 'PO ' || p_po_id || ' is ' || v_status);
    END IF;

    FOR r IN (SELECT product_id, quantity - received_qty AS outstanding
              FROM   purchase_details
              WHERE  po_id = p_po_id AND received_qty < quantity
              ORDER  BY product_id)
    LOOP
      receive_stock(p_po_id, r.product_id, r.outstanding);
    END LOOP;
  END receive_full_po;

  ------------------------------------------------------------------
  PROCEDURE cancel_po (p_po_id IN NUMBER) IS
    v_status purchase_order.status%TYPE;
  BEGIN
    v_status := po_status(p_po_id);
    IF v_status <> 'PENDING' THEN
      RAISE_APPLICATION_ERROR(-20008,
        'PO ' || p_po_id || ' is ' || v_status || '; only PENDING orders can be cancelled');
    END IF;

    UPDATE purchase_order SET status = 'CANCELLED' WHERE po_id = p_po_id;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END cancel_po;

  ------------------------------------------------------------------
  PROCEDURE print_po (p_po_id IN NUMBER) IS
    v_supplier  supplier.supplier_name%TYPE;
    v_warehouse warehouse.warehouse_name%TYPE;
    v_status    purchase_order.status%TYPE;
    v_date      purchase_order.order_date%TYPE;
  BEGIN
    BEGIN
      SELECT s.supplier_name, w.warehouse_name, po.status, po.order_date
      INTO   v_supplier, v_warehouse, v_status, v_date
      FROM   purchase_order po
      JOIN   supplier  s ON s.supplier_id  = po.supplier_id
      JOIN   warehouse w ON w.warehouse_id = po.warehouse_id
      WHERE  po.po_id = p_po_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Purchase order ' || p_po_id || ' not found');
    END;

    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('PO ' || p_po_id || '  |  ' || v_status || '  |  ' || TO_CHAR(v_date, 'DD-Mon-YYYY'));
    DBMS_OUTPUT.PUT_LINE('Supplier : ' || v_supplier);
    DBMS_OUTPUT.PUT_LINE('Deliver to: ' || v_warehouse);
    DBMS_OUTPUT.PUT_LINE(RPAD('Product', 28) || LPAD('Ordered', 9) || LPAD('Received', 10) || LPAD('Unit cost', 12));

    FOR r IN (SELECT p.product_name, pd.quantity, pd.received_qty, pd.unit_cost
              FROM   purchase_details pd
              JOIN   product p ON p.product_id = pd.product_id
              WHERE  pd.po_id = p_po_id
              ORDER  BY p.product_id)
    LOOP
      DBMS_OUTPUT.PUT_LINE(RPAD(r.product_name, 28) || LPAD(r.quantity, 9)
                           || LPAD(r.received_qty, 10) || LPAD(TO_CHAR(r.unit_cost, 'FM999,990.00'), 12));
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('PO total: ' || TO_CHAR(get_po_total(p_po_id), 'FM999,999,990.00'));
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
  END print_po;

END pkg_procurement;
/
SHOW ERRORS
