-- =====================================================================
-- 04_packages/pkg_inventory.sql             OWNER: Ayesha Tahir
-- Inventory operations: stock lookup, dispatch, transfer, low-stock check
-- Error codes used: -20100 to -20199
-- =====================================================================
CREATE OR REPLACE PACKAGE pkg_inventory AS

  FUNCTION get_stock (
    p_product_id   IN NUMBER,
    p_warehouse_id IN NUMBER
  ) RETURN NUMBER;

  PROCEDURE dispatch_stock (
    p_product_id    IN NUMBER,
    p_warehouse_id  IN NUMBER,
    p_quantity      IN NUMBER,
    p_dispatched_by IN NUMBER,
    p_destination   IN VARCHAR2
  );

  PROCEDURE transfer_stock (
    p_product_id        IN NUMBER,
    p_from_warehouse_id IN NUMBER,
    p_to_warehouse_id   IN NUMBER,
    p_quantity          IN NUMBER,
    p_transferred_by    IN NUMBER
  );

  PROCEDURE check_low_stock;

END pkg_inventory;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY pkg_inventory AS

  ------------------------------------------------------------------
  FUNCTION get_stock (
    p_product_id   IN NUMBER,
    p_warehouse_id IN NUMBER
  ) RETURN NUMBER IS
    v_qty NUMBER;
  BEGIN
    SELECT quantity INTO v_qty
    FROM   inventory
    WHERE  product_id = p_product_id AND warehouse_id = p_warehouse_id;
    RETURN v_qty;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 0;
  END get_stock;

  ------------------------------------------------------------------
  PROCEDURE dispatch_stock (
    p_product_id    IN NUMBER,
    p_warehouse_id  IN NUMBER,
    p_quantity      IN NUMBER,
    p_dispatched_by IN NUMBER,
    p_destination   IN VARCHAR2
  ) IS
    v_avail       NUMBER;
    v_dispatch_id NUMBER;
  BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
      RAISE_APPLICATION_ERROR(-20100, 'Dispatch quantity must be greater than zero');
    END IF;

    v_avail := get_stock(p_product_id, p_warehouse_id);
    IF p_quantity > v_avail THEN
      RAISE_APPLICATION_ERROR(-20101,
        'Insufficient stock: requested ' || p_quantity || ', available ' || v_avail);
    END IF;

    -- 1. Deduct stock from INVENTORY
    UPDATE inventory
    SET    quantity = quantity - p_quantity,
           last_updated = SYSDATE
    WHERE  product_id = p_product_id AND warehouse_id = p_warehouse_id;

    -- 2. Log into STOCK_DISPATCH
    v_dispatch_id := seq_dispatch.NEXTVAL;
    INSERT INTO stock_dispatch
           (dispatch_id, product_id, warehouse_id, quantity, dispatched_by, dispatch_date, destination)
    VALUES (v_dispatch_id, p_product_id, p_warehouse_id, p_quantity, p_dispatched_by, SYSDATE, p_destination);

    -- 3. Log into STOCK_TRANSACTION
    INSERT INTO stock_transaction
           (txn_id, product_id, warehouse_id, txn_type, quantity, txn_date, reference_id)
    VALUES (seq_stock_txn.NEXTVAL, p_product_id, p_warehouse_id, 'DISPATCH', p_quantity, SYSDATE, v_dispatch_id);

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END dispatch_stock;

  ------------------------------------------------------------------
  PROCEDURE transfer_stock (
    p_product_id        IN NUMBER,
    p_from_warehouse_id IN NUMBER,
    p_to_warehouse_id   IN NUMBER,
    p_quantity          IN NUMBER,
    p_transferred_by    IN NUMBER
  ) IS
    v_avail       NUMBER;
    v_transfer_id NUMBER;
  BEGIN
    SAVEPOINT before_transfer;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
      RAISE_APPLICATION_ERROR(-20100, 'Transfer quantity must be greater than zero');
    END IF;

    IF p_from_warehouse_id = p_to_warehouse_id THEN
      RAISE_APPLICATION_ERROR(-20102, 'Source and destination warehouses cannot be the same');
    END IF;

    v_avail := get_stock(p_product_id, p_from_warehouse_id);
    IF p_quantity > v_avail THEN
      RAISE_APPLICATION_ERROR(-20103,
        'Insufficient stock in source warehouse: requested ' || p_quantity || ', available ' || v_avail);
    END IF;

    -- 1. Deduct from source warehouse
    UPDATE inventory
    SET    quantity = quantity - p_quantity,
           last_updated = SYSDATE
    WHERE  product_id = p_product_id AND warehouse_id = p_from_warehouse_id;

    -- 2. Add to destination warehouse (insert if not present yet)
    MERGE INTO inventory i
    USING (SELECT p_product_id AS product_id, p_to_warehouse_id AS warehouse_id FROM dual) s
    ON    (i.product_id = s.product_id AND i.warehouse_id = s.warehouse_id)
    WHEN MATCHED THEN
      UPDATE SET i.quantity = i.quantity + p_quantity, i.last_updated = SYSDATE
    WHEN NOT MATCHED THEN
      INSERT (product_id, warehouse_id, quantity, last_updated)
      VALUES (s.product_id, s.warehouse_id, p_quantity, SYSDATE);

    -- 3. Record in STOCK_TRANSFER
    v_transfer_id := seq_transfer.NEXTVAL;
    INSERT INTO stock_transfer
           (transfer_id, product_id, from_warehouse_id, to_warehouse_id, quantity, transferred_by, transfer_date)
    VALUES (v_transfer_id, p_product_id, p_from_warehouse_id, p_to_warehouse_id, p_quantity, p_transferred_by, SYSDATE);

    -- 4. Log TRANSFER_OUT and TRANSFER_IN in STOCK_TRANSACTION
    INSERT INTO stock_transaction
           (txn_id, product_id, warehouse_id, txn_type, quantity, txn_date, reference_id)
    VALUES (seq_stock_txn.NEXTVAL, p_product_id, p_from_warehouse_id, 'TRANSFER_OUT', p_quantity, SYSDATE, v_transfer_id);

    INSERT INTO stock_transaction
           (txn_id, product_id, warehouse_id, txn_type, quantity, txn_date, reference_id)
    VALUES (seq_stock_txn.NEXTVAL, p_product_id, p_to_warehouse_id, 'TRANSFER_IN', p_quantity, SYSDATE, v_transfer_id);

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO before_transfer;
      ROLLBACK;
      RAISE;
  END transfer_stock;

  ------------------------------------------------------------------
  PROCEDURE check_low_stock IS
    v_found BOOLEAN := FALSE;
  BEGIN
    DBMS_OUTPUT.PUT_LINE('=== LOW STOCK ALERT REPORT ===');
    FOR r IN (SELECT i.warehouse_id, w.warehouse_name, i.product_id, p.product_name,
                     i.quantity, i.min_stock_level
              FROM   inventory i
              JOIN   product   p ON p.product_id   = i.product_id
              JOIN   warehouse w ON w.warehouse_id = i.warehouse_id
              WHERE  i.quantity < i.min_stock_level
              ORDER  BY i.warehouse_id, i.product_id)
    LOOP
      v_found := TRUE;
      DBMS_OUTPUT.PUT_LINE('Warehouse: ' || r.warehouse_name || ' | Product: ' || r.product_name ||
                           ' | Current: ' || r.quantity || ' | Min Level: ' || r.min_stock_level);
    END LOOP;

    IF NOT v_found THEN
      DBMS_OUTPUT.PUT_LINE('All products are above minimum stock levels.');
    END IF;
  END check_low_stock;

END pkg_inventory;
/
SHOW ERRORS