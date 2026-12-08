-- =====================================================================
-- dev_stubs/stub_inventory.sql        TEMPORARY STAND-IN
-- Placeholder for Tahir's INVENTORY table (agreed contract), so that
-- PKG_PROCUREMENT compiles and can be tested.
-- TAHIR: when 02_inventory_ops/create_tables.sql is ready, delete this file
-- and replace its line in install.sql with your real script.
-- =====================================================================
CREATE TABLE inventory (
  product_id    NUMBER(8)   NOT NULL,
  warehouse_id  NUMBER(4)   NOT NULL,
  quantity      NUMBER(10)  DEFAULT 0 NOT NULL,
  last_updated  DATE        DEFAULT SYSDATE,
  CONSTRAINT pk_inventory     PRIMARY KEY (product_id, warehouse_id),
  CONSTRAINT fk_inv_product   FOREIGN KEY (product_id)   REFERENCES product (product_id),
  CONSTRAINT fk_inv_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT ck_inv_qty       CHECK (quantity >= 0)
);

PROMPT Temporary stub table created: INVENTORY.
