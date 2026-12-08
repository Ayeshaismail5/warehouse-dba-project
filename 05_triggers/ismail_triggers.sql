-- =====================================================================
-- 05_triggers/ismail_triggers.sql         OWNER: Ayesha Ismail
-- 1) Auto-ID triggers (BEFORE INSERT, take the next sequence value if no id given)
-- 2) TRG_PD_BLOCK_CLOSED_PO: no new items on a RECEIVED / CANCELLED PO
-- 3) TRG_PD_SYNC_PO_STATUS : compound trigger that keeps PO status in step with
--    received quantities (PENDING -> PARTIAL -> RECEIVED). A compound trigger is used
--    to avoid the "mutating table" error (ORA-04091) when re-reading PURCHASE_DETAILS.
-- NOTE: INVENTORY is NOT updated by triggers; receive_stock does it (agreed rule).
-- =====================================================================

CREATE OR REPLACE TRIGGER trg_category_bi
BEFORE INSERT ON category FOR EACH ROW
BEGIN
  IF :NEW.category_id IS NULL THEN :NEW.category_id := seq_category.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_product_bi
BEFORE INSERT ON product FOR EACH ROW
BEGIN
  IF :NEW.product_id IS NULL THEN :NEW.product_id := seq_product.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_supplier_bi
BEFORE INSERT ON supplier FOR EACH ROW
BEGIN
  IF :NEW.supplier_id IS NULL THEN :NEW.supplier_id := seq_supplier.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_warehouse_bi
BEFORE INSERT ON warehouse FOR EACH ROW
BEGIN
  IF :NEW.warehouse_id IS NULL THEN :NEW.warehouse_id := seq_warehouse.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_employee_bi
BEFORE INSERT ON employee FOR EACH ROW
BEGIN
  IF :NEW.employee_id IS NULL THEN :NEW.employee_id := seq_employee.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_po_bi
BEFORE INSERT ON purchase_order FOR EACH ROW
BEGIN
  IF :NEW.po_id IS NULL THEN :NEW.po_id := seq_po.NEXTVAL; END IF;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_pd_block_closed_po
BEFORE INSERT ON purchase_details
FOR EACH ROW
DECLARE
  v_status purchase_order.status%TYPE;
BEGIN
  SELECT status INTO v_status FROM purchase_order WHERE po_id = :NEW.po_id;
  IF v_status IN ('RECEIVED', 'CANCELLED') THEN
    RAISE_APPLICATION_ERROR(-20010, 'PO ' || :NEW.po_id || ' is ' || v_status || '; items cannot be added');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL;   -- the foreign key reports a missing PO
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_pd_sync_po_status
FOR UPDATE OF received_qty ON purchase_details
COMPOUND TRIGGER

  TYPE t_po_list IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  g_pos t_po_list;

  AFTER EACH ROW IS
  BEGIN
    g_pos(g_pos.COUNT + 1) := :NEW.po_id;   -- remember which POs were touched
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_ordered  NUMBER;
    v_received NUMBER;
  BEGIN
    FOR i IN 1 .. g_pos.COUNT LOOP
      SELECT SUM(quantity), SUM(received_qty)
      INTO   v_ordered, v_received
      FROM   purchase_details
      WHERE  po_id = g_pos(i);

      UPDATE purchase_order
      SET    status = CASE
                        WHEN v_received = 0          THEN 'PENDING'
                        WHEN v_received >= v_ordered THEN 'RECEIVED'
                        ELSE 'PARTIAL'
                      END
      WHERE  po_id = g_pos(i)
      AND    status <> 'CANCELLED';
    END LOOP;
  END AFTER STATEMENT;

END trg_pd_sync_po_status;
/
SHOW ERRORS
