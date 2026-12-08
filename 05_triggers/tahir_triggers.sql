-- =====================================================================
-- 05_triggers/tahir_triggers.sql            OWNER: Ayesha Tahir
-- 1) Block negative stock on INVENTORY
-- 2) Low-stock warning trigger on INVENTORY (uses :NEW only -> no ORA-04091)
-- 3) Audit triggers on PRODUCT and INVENTORY logging into AUDIT_LOG
-- =====================================================================

-- 1. Block negative stock
CREATE OR REPLACE TRIGGER trg_inv_block_negative
BEFORE INSERT OR UPDATE OF quantity ON inventory
FOR EACH ROW
BEGIN
  IF :NEW.quantity < 0 THEN
    RAISE_APPLICATION_ERROR(-20104,
      'Stock cannot be negative for Product ' || :NEW.product_id || ' in Warehouse ' || :NEW.warehouse_id);
  END IF;
END;
/
SHOW ERRORS

-- 2. Low-stock warning trigger
CREATE OR REPLACE TRIGGER trg_inv_low_stock
AFTER INSERT OR UPDATE OF quantity ON inventory
FOR EACH ROW
DECLARE
  v_min_stock product.min_stock_level%TYPE;
BEGIN
  SELECT min_stock_level INTO v_min_stock
  FROM   product
  WHERE  product_id = :NEW.product_id;

  IF :NEW.quantity < v_min_stock THEN
    DBMS_OUTPUT.PUT_LINE('WARNING [Low Stock]: Product ' || :NEW.product_id ||
                         ' in Warehouse ' || :NEW.warehouse_id ||
                         ' dropped to ' || :NEW.quantity ||
                         ' (Min: ' || v_min_stock || ')');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL;
END;
/
SHOW ERRORS

-- 3. Audit trigger on PRODUCT
CREATE OR REPLACE TRIGGER trg_audit_product
AFTER INSERT OR UPDATE OR DELETE ON product
FOR EACH ROW
DECLARE
  v_op  VARCHAR2(10);
  v_id  VARCHAR2(100);
  v_old VARCHAR2(400);
  v_new VARCHAR2(400);
BEGIN
  IF INSERTING THEN
    v_op  := 'INSERT';
    v_id  := TO_CHAR(:NEW.product_id);
    v_old := NULL;
    v_new := 'Name=' || :NEW.product_name || ', Price=' || :NEW.unit_price;
  ELSIF UPDATING THEN
    v_op  := 'UPDATE';
    v_id  := TO_CHAR(:NEW.product_id);
    v_old := 'Name=' || :OLD.product_name || ', Price=' || :OLD.unit_price;
    v_new := 'Name=' || :NEW.product_name || ', Price=' || :NEW.unit_price;
  ELSIF DELETING THEN
    v_op  := 'DELETE';
    v_id  := TO_CHAR(:OLD.product_id);
    v_old := 'Name=' || :OLD.product_name || ', Price=' || :OLD.unit_price;
    v_new := NULL;
  END IF;

  INSERT INTO audit_log (audit_id, table_name, operation, record_id, old_value, new_value, changed_by, change_date)
  VALUES (seq_audit.NEXTVAL, 'PRODUCT', v_op, v_id, v_old, v_new, USER, SYSDATE);
END;
/
SHOW ERRORS

-- 4. Audit trigger on INVENTORY
CREATE OR REPLACE TRIGGER trg_audit_inventory
AFTER INSERT OR UPDATE OR DELETE ON inventory
FOR EACH ROW
DECLARE
  v_op  VARCHAR2(10);
  v_id  VARCHAR2(100);
  v_old VARCHAR2(400);
  v_new VARCHAR2(400);
BEGIN
  IF INSERTING THEN
    v_op  := 'INSERT';
    v_id  := 'P' || :NEW.product_id || '-W' || :NEW.warehouse_id;
    v_old := NULL;
    v_new := 'Qty=' || :NEW.quantity;
  ELSIF UPDATING THEN
    v_op  := 'UPDATE';
    v_id  := 'P' || :NEW.product_id || '-W' || :NEW.warehouse_id;
    v_old := 'Qty=' || :OLD.quantity;
    v_new := 'Qty=' || :NEW.quantity;
  ELSIF DELETING THEN
    v_op  := 'DELETE';
    v_id  := 'P' || :OLD.product_id || '-W' || :OLD.warehouse_id;
    v_old := 'Qty=' || :OLD.quantity;
    v_new := NULL;
  END IF;

  INSERT INTO audit_log (audit_id, table_name, operation, record_id, old_value, new_value, changed_by, change_date)
  VALUES (seq_audit.NEXTVAL, 'INVENTORY', v_op, v_id, v_old, v_new, USER, SYSDATE);
END;
/
SHOW ERRORS