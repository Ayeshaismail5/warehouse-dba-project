-- =====================================================================
-- dev_stubs/stub_stock_transaction.sql        TEMPORARY STAND-IN
-- Placeholder for Tooba's STOCK_TRANSACTION table and its sequence
-- SEQ_STOCK_TXN (agreed contract), so PKG_PROCUREMENT compiles and can be tested.
-- TOOBA: when 03_reporting_admin/create_stock_transaction.sql is ready (it must
-- create a sequence named SEQ_STOCK_TXN), delete this file and replace its line
-- in install.sql with your real script.
-- =====================================================================
CREATE SEQUENCE seq_stock_txn START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE stock_transaction (
  txn_id        NUMBER(12)   CONSTRAINT pk_stock_txn PRIMARY KEY,
  product_id    NUMBER(8)    NOT NULL,
  warehouse_id  NUMBER(4)    NOT NULL,
  txn_type      VARCHAR2(20) NOT NULL,
  quantity      NUMBER(10)   NOT NULL,
  txn_date      DATE         DEFAULT SYSDATE NOT NULL,
  reference_id  NUMBER(10),
  CONSTRAINT fk_txn_product   FOREIGN KEY (product_id)   REFERENCES product (product_id),
  CONSTRAINT fk_txn_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT ck_txn_type      CHECK (txn_type IN ('RECEIPT','DISPATCH','TRANSFER_IN','TRANSFER_OUT'))
);

PROMPT Temporary stub table created: STOCK_TRANSACTION (+ SEQ_STOCK_TXN).
