-- =====================================================================
-- 03_reporting_admin/create_stock_transaction.sql   OWNER: Tooba
-- Partitioned STOCK_TRANSACTION table (RANGE by txn_date) + SEQ_STOCK_TXN
-- =====================================================================

CREATE TABLE stock_transaction (
  txn_id        NUMBER(12)    NOT NULL,
  product_id    NUMBER(8)     NOT NULL,
  warehouse_id  NUMBER(4)     NOT NULL,
  txn_type      VARCHAR2(20)  NOT NULL,
  quantity      NUMBER(10)    NOT NULL,
  txn_date      DATE          DEFAULT SYSDATE NOT NULL,
  reference_id  NUMBER(10),
  CONSTRAINT pk_stock_txn       PRIMARY KEY (txn_id),
  CONSTRAINT fk_stxn_product    FOREIGN KEY (product_id)   REFERENCES product (product_id),
  CONSTRAINT fk_stxn_warehouse  FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT ck_stxn_qty        CHECK (quantity > 0),
  CONSTRAINT ck_stxn_type       CHECK (txn_type IN ('RECEIPT', 'DISPATCH', 'TRANSFER_IN', 'TRANSFER_OUT'))
)
PARTITION BY RANGE (txn_date) (
  PARTITION p_2026_q1 VALUES LESS THAN (DATE '2026-04-01'),
  PARTITION p_2026_q2 VALUES LESS THAN (DATE '2026-07-01'),
  PARTITION p_2026_q3 VALUES LESS THAN (DATE '2026-10-01'),
  PARTITION p_2026_q4 VALUES LESS THAN (DATE '2027-01-01'),
  PARTITION p_future  VALUES LESS THAN (MAXVALUE)
);

CREATE SEQUENCE seq_stock_txn START WITH 1 INCREMENT BY 1 NOCACHE;

PROMPT Tooba table and sequence created: STOCK_TRANSACTION (range partitioned by txn_date), SEQ_STOCK_TXN.
