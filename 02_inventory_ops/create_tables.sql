-- =====================================================================
-- 02_inventory_ops/create_tables.sql      OWNER: Ayesha Tahir
-- Creates INVENTORY, STOCK_DISPATCH, STOCK_TRANSFER, AUDIT_LOG & sequences
-- =====================================================================

-- 1. INVENTORY (Composite PK: product_id, warehouse_id)
CREATE TABLE inventory (
  product_id       NUMBER(8)   NOT NULL,
  warehouse_id     NUMBER(4)   NOT NULL,
  quantity         NUMBER(10)  DEFAULT 0 NOT NULL,
  min_stock_level  NUMBER(10)  DEFAULT 10 NOT NULL,
  last_updated     DATE        DEFAULT SYSDATE,
  CONSTRAINT pk_inventory       PRIMARY KEY (product_id, warehouse_id),
  CONSTRAINT fk_inv_product     FOREIGN KEY (product_id)   REFERENCES product (product_id),
  CONSTRAINT fk_inv_warehouse   FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT ck_inv_qty         CHECK (quantity >= 0),
  CONSTRAINT ck_inv_min_stock   CHECK (min_stock_level >= 0)
);

-- 2. STOCK_DISPATCH
CREATE TABLE stock_dispatch (
  dispatch_id      NUMBER(10)    NOT NULL,
  product_id       NUMBER(8)     NOT NULL,
  warehouse_id     NUMBER(4)     NOT NULL,
  quantity         NUMBER(10)    NOT NULL,
  dispatched_by    NUMBER(8)     NOT NULL,
  dispatch_date    DATE          DEFAULT SYSDATE NOT NULL,
  destination      VARCHAR2(100) NOT NULL,
  CONSTRAINT pk_stock_dispatch  PRIMARY KEY (dispatch_id),
  CONSTRAINT fk_disp_product    FOREIGN KEY (product_id)    REFERENCES product (product_id),
  CONSTRAINT fk_disp_warehouse  FOREIGN KEY (warehouse_id)  REFERENCES warehouse (warehouse_id),
  CONSTRAINT fk_disp_employee   FOREIGN KEY (dispatched_by) REFERENCES employee (employee_id),
  CONSTRAINT ck_disp_qty        CHECK (quantity > 0)
);

-- 3. STOCK_TRANSFER
CREATE TABLE stock_transfer (
  transfer_id        NUMBER(10) NOT NULL,
  product_id         NUMBER(8)  NOT NULL,
  from_warehouse_id  NUMBER(4)  NOT NULL,
  to_warehouse_id    NUMBER(4)  NOT NULL,
  quantity           NUMBER(10) NOT NULL,
  transferred_by     NUMBER(8)  NOT NULL,
  transfer_date      DATE       DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_stock_transfer  PRIMARY KEY (transfer_id),
  CONSTRAINT fk_trf_product     FOREIGN KEY (product_id)        REFERENCES product (product_id),
  CONSTRAINT fk_trf_from_wh     FOREIGN KEY (from_warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT fk_trf_to_wh       FOREIGN KEY (to_warehouse_id)   REFERENCES warehouse (warehouse_id),
  CONSTRAINT fk_trf_employee    FOREIGN KEY (transferred_by)    REFERENCES employee (employee_id),
  CONSTRAINT ck_trf_qty         CHECK (quantity > 0),
  CONSTRAINT ck_trf_diff_wh     CHECK (from_warehouse_id <> to_warehouse_id)
);

-- 4. AUDIT_LOG
CREATE TABLE audit_log (
  audit_id      NUMBER(12)     NOT NULL,
  table_name    VARCHAR2(50)   NOT NULL,
  operation     VARCHAR2(10)   NOT NULL,
  record_id     VARCHAR2(100)  NOT NULL,
  old_value     VARCHAR2(400),
  new_value     VARCHAR2(400),
  changed_by    VARCHAR2(100)  DEFAULT USER NOT NULL,
  change_date   DATE           DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_audit_log       PRIMARY KEY (audit_id),
  CONSTRAINT ck_audit_op        CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'))
);

-- Sequences
CREATE SEQUENCE seq_dispatch START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_transfer START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit    START WITH 1 INCREMENT BY 1 NOCACHE;

PROMPT Tahir tables and sequences created: INVENTORY, STOCK_DISPATCH, STOCK_TRANSFER, AUDIT_LOG.