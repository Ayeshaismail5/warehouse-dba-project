-- =====================================================================
-- 06_data/history_data.sql                          OWNER: Tooba
-- Sample STOCK_TRANSACTION rows spread across Q1-Q4 2026 partitions
-- Uses existing IDs only (products 101-130, warehouses 1-3).
-- =====================================================================

-- Q1 2026 (p_2026_q1)
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 101, 1, 'RECEIPT',      20, DATE '2026-01-10', 5001);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 102, 1, 'DISPATCH',     15, DATE '2026-01-22', 9001);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 105, 2, 'RECEIPT',      80, DATE '2026-02-14', 5002);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 105, 2, 'TRANSFER_OUT', 20, DATE '2026-03-05', 8001);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 105, 1, 'TRANSFER_IN',  20, DATE '2026-03-05', 8001);

-- Q2 2026 (p_2026_q2)
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 103, 1, 'RECEIPT',      40, DATE '2026-04-12', 5001);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 102, 1, 'DISPATCH',     25, DATE '2026-04-28', 9002);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 106, 2, 'DISPATCH',     30, DATE '2026-05-19', 9003);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 113, 3, 'RECEIPT',      30, DATE '2026-06-08', 5004);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 113, 3, 'DISPATCH',     10, DATE '2026-06-25', 9004);

-- Q3 2026 (p_2026_q3)
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 109, 1, 'RECEIPT',     100, DATE '2026-07-15', 5003);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 102, 1, 'DISPATCH',     35, DATE '2026-08-03', 9005);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 116, 2, 'RECEIPT',     120, DATE '2026-08-20', 5005);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 101, 1, 'DISPATCH',     12, DATE '2026-09-10', 9006);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 114, 3, 'DISPATCH',      5, DATE '2026-09-28', 9007);

-- Q4 2026 (p_2026_q4)
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 107, 2, 'RECEIPT',     150, DATE '2026-10-11', 5002);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 102, 1, 'DISPATCH',     20, DATE '2026-10-29', 9008);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 101, 1, 'DISPATCH',      8, DATE '2026-11-14', 9009);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 115, 3, 'TRANSFER_OUT',  4, DATE '2026-11-22', 8002);
INSERT INTO stock_transaction VALUES (seq_stock_txn.NEXTVAL, 115, 1, 'TRANSFER_IN',   4, DATE '2026-11-22', 8002);

COMMIT;
PROMPT Tooba historical STOCK_TRANSACTION sample data loaded (20 rows across Q1-Q4 2026).
