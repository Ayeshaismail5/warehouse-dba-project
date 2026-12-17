-- =====================================================================
-- tests/test_reporting.sql                          OWNER: Tooba
-- Verifies Part 3: Partitioning, Materialized Views, and PKG_REPORTS
-- =====================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100

PROMPT ===== 1. Partition Verification =====
SELECT table_name, partition_name, high_value
FROM   user_tab_partitions
WHERE  table_name = 'STOCK_TRANSACTION'
ORDER  BY partition_position;

PROMPT ===== 2. Rows per Partition =====
SELECT 'p_2026_q1' AS partition_name, COUNT(*) AS row_cnt FROM stock_transaction PARTITION (p_2026_q1)
UNION ALL
SELECT 'p_2026_q2', COUNT(*) FROM stock_transaction PARTITION (p_2026_q2)
UNION ALL
SELECT 'p_2026_q3', COUNT(*) FROM stock_transaction PARTITION (p_2026_q3)
UNION ALL
SELECT 'p_2026_q4', COUNT(*) FROM stock_transaction PARTITION (p_2026_q4);

PROMPT ===== 3. Refresh Materialized Views and Run PKG_REPORTS =====
EXEC pkg_reports.refresh_all_mviews;
EXEC pkg_reports.show_warehouse_summary;
EXEC pkg_reports.show_incoming_vs_outgoing;
EXEC pkg_reports.show_most_dispatched(1);
